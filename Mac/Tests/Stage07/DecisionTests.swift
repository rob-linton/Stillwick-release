import Foundation

/// Exercise the live worker with a controlled permit and a village clock.
/// Only the final test consumes a confirmation, without a second worker.
@main @MainActor
enum DecisionTests {
    private static let streets = District(StreetPanel.allCases)
    private static let minute = NeighbourShift.duration / 60

    static func main() async throws {
        governor()
        requests()
        signals()
        GuestComparison.fortnight()
        try VisitTests.compare()
        try await fallback()
        try await cancellation()
        try await dinner()
        print("Tea decision checks passed for admission, cancellation, fallback, signals and dinner replay")
    }

    /// With this seed the first evening is a tie. By the second the tea
    /// keeper has seen enough for a unique choice different from the rules.
    private static func evening(day: Int = 2, at: Int = 30) -> VillageState {
        var state = VillageState(seed: 1, streets: streets)
        state.advance(((day - 1) * 1440 + 12 * 60 + at) * minute, streets: streets)
        precondition(state.valid && state.date.hour == 18 && state.date.minute == at)
        return state
    }

    private static func living(_ state: VillageState) -> VillageAgent {
        var agent = VillageAgent(state, streets: streets)
        agent.start(0, streets: streets)
        return agent
    }

    private static func governor() {
        func allows(_ idle: Double, _ load: Double, power: Bool = true, nominal: Bool = true) -> Bool {
            TeaWorker.Conditions(allowed: power, nominal: nominal, idle: idle, load: load).admitted
        }
        precondition(allows(120, 0) && allows(121, 0.849))
        precondition(!allows(119.999, 0) && !allows(.nan, 0) && !allows(.infinity, 0))
        precondition(!allows(300, 0, power: false) && !allows(300, 0, nominal: false))
        for load in [-1.0, 0.85, 1, .nan, .infinity] { precondition(!allows(300, load)) }
    }

    private static func requests() {
        precondition(TeaRequest(evening(at: 29)) == nil && TeaRequest(evening(at: 57)) != nil)
        precondition(TeaRequest(evening(at: 58)) == nil)
        let state = evening(), request = TeaRequest(state)!
        let town = state.neighbourhood, guests = Invitation.guests
        precondition(guests == [.baker, .elder, .post, .fisher, .fruit])
        precondition(request.village == state.village && request.revision == town.revision)
        precondition(request.day == state.date.day && !request.facts.isEmpty)
        precondition(request.facts == town.society.memories.known(to: .tea))
        precondition(request.options == guests.map { town.features(for: $0, on: request.day) })
        precondition(TeaWorker.rank([]) == nil && TeaWorker.rank(request.options + request.options) == nil)
        precondition(TeaWorker.rank(TeaRequest(evening(day: 1))!.options) == nil)
        for (label, guest) in guests.enumerated() {
            let answer = request.invitation(label: label)!
            precondition(answer.valid && answer.guest == guest && answer.day == request.day)
            precondition(answer.provider == TeaRanker.version && answer.evidence == request.facts.map(\.mark))
            precondition(answer.signal == request.day * 10 + label)
        }
        func invalid(_ marks: [Int], guest: Neighbour = .post, provider: String = TeaRanker.version) -> Bool {
            !Invitation(day: request.day, guest: guest, provider: provider, evidence: marks).valid
        }
        precondition(invalid([], guest: .child) && invalid([], provider: "unknown"))
        precondition(invalid([-1]) && invalid([1, 1]) && invalid(Array(0...Recollections.capacity)))
        precondition(invalid([(state.elapsed + 30 * minute) * 16]))
        for day in [0, Int.max] {
            let invite = Invitation(day: day, guest: .post, provider: TeaRanker.version, evidence: [])
            precondition(!invite.valid && invite.signal == nil)
        }
        // A real mark belonging to someone else cannot explain this choice.
        let other = town.society.memories.events.first { event in
            !request.facts.contains { $0.mark == event.mark }
        }!
        var forged = state
        forged.record(Invitation(day: request.day, guest: .post, provider: TeaRanker.version, evidence: [other.mark]))
        precondition(!forged.valid)
        forged.advance(30 * minute, streets: streets)
        precondition(!forged.valid)
        var agent = VillageAgent(state, streets: streets)
        precondition(!agent.accept(request, label: 1))
        agent.start(0, streets: streets)
        for label in [Int.min, -1, guests.count, Int.max] {
            precondition(request.invitation(label: label) == nil && !agent.accept(request, label: label))
        }
        // Same date and memories in another village still produce a distinct request.
        precondition(!agent.accept(TeaRequest(evening())!, label: 1))
        var tomorrow = state
        tomorrow.advance(1440 * minute, streets: streets)
        var future = living(tomorrow)
        precondition(!future.accept(request, label: 1) && future.state == tomorrow)
        precondition(agent.accept(request, label: 2))
        let accepted = agent.state
        precondition(TeaRequest(accepted) == nil && !agent.accept(request, label: 1) && agent.state == accepted)
    }

    private static func signals() {
        let ticket = UUID(), prefix = ticket.uuidString + "."
        func parse(_ suffix: String, _ kind: SceneSignal.Kind = .ack) -> SceneSignal? {
            SceneSignal(kind, object: prefix + suffix)
        }
        precondition(parse("1")?.number == 1 && parse("1")?.invitation == nil)
        for day in [1, 24_000_000] {
            for guest in Invitation.guests {
                let code = Invitation(day: day, guest: guest, provider: TeaRanker.version, evidence: []).signal!
                let signal = parse("\(UInt64.max).\(code)")!
                precondition(signal.ticket == ticket && signal.number == UInt64.max && signal.invitation == code)
            }
        }
        for suffix in ["", "0.10", "1.", ".10", "2.0", "2.15", "2.240000010", "2.+10",
                       "01.10", "1.010", "1.10.", "1.10.11", "1.-10", "1.12 ", "1.\(Int.max)"] {
            precondition(parse(suffix) == nil, suffix)
        }
        for kind: SceneSignal.Kind in [.request, .pulse, .repeatAck, .ready, .finish, .abandon, .revoke] {
            let n = [.request, .pulse, .repeatAck].contains(kind) ? 2 : 0
            precondition(parse("\(n)", kind) != nil && parse("\(n).10", kind) == nil)
        }
        precondition(SceneSignal(.ack, object: "invalid.1.10") == nil)
    }

    private static func waitUntil(_ ready: () -> Bool) async throws {
        let deadline = ContinuousClock.now + .seconds(3)
        while !ready() {
            precondition(ContinuousClock.now < deadline, "Tea worker did not drain")
            try await Task.sleep(for: .milliseconds(1))
        }
    }

    private final class Permit { var allowed = true }

    /// No malformed or expired attempt may remove a regular visit, retry
    /// the same day or leave an extra memory behind at the dinner table.
    private static func expectRules(_ worker: TeaWorker, _ input: VillageAgent, now: Double) {
        var agent = input
        precondition(!worker.sample(&agent, now: now) && !worker.working)
        precondition(agent.state == input.state)
        var direct = input.state
        let remaining = 90 - direct.date.minute
        direct.advance(remaining * minute, streets: streets)
        for i in 1...remaining {
            let instant = now + Double(i) / 2
            agent.update(instant)
            precondition(!worker.sample(&agent, now: instant) && !worker.working)
        }
        precondition(agent.state == direct && direct.valid)
        let invite = direct.neighbourhood.society.invitation!
        precondition(invite.day == direct.date.day && invite.provider == Invitation.rules && invite.signal == nil)
    }

    private static func fallback() async throws {
        let permit = Permit(), state = evening()
        var paused = VillageAgent(state, streets: streets)
        let resting = TeaWorker(permitted: { true })
        precondition(!resting.sample(&paused, now: 0) && !resting.working)
        permit.allowed = false
        let worker = TeaWorker(permitted: { permit.allowed })
        var agent = living(state)
        precondition(!worker.sample(&agent, now: 0) && !worker.working)
        permit.allowed = true
        expectRules(worker, agent, now: 0)
        expectRules(resting, living(evening(at: 45)), now: 0)
        precondition(!resting.working)
        var first = living(evening(day: 1))
        let tie = TeaWorker(permitted: { true })
        precondition(!tie.sample(&first, now: 0) && tie.working)
        try await waitUntil { !tie.working }
        expectRules(tie, first, now: 0)
        // A fresh evening opens exactly one new attempt, even after a tie.
        var tomorrow = first.state
        tomorrow.advance((1440 + 14) * minute, streets: streets)
        var lastChance = living(tomorrow)
        precondition(lastChance.state.date.minute == 44 && !tie.sample(&lastChance, now: 0))
        try await waitUntil { !tie.working }
        lastChance.update(1.25)
        precondition(tie.sample(&lastChance, now: 1.25) && lastChance.state.valid)
        for label: Int? in [nil, -1, Invitation.guests.count, .max] {
            let malformed = TeaWorker(permitted: { true }, judge: { _ in label })
            precondition(!malformed.sample(&agent, now: 0) && malformed.working)
            try await waitUntil { !malformed.working }
            expectRules(malformed, agent, now: 0)
        }
        let slow = TeaWorker(permitted: { true }, judge: { _ in
            Thread.sleep(forTimeInterval: 0.12)
            return 1
        })
        precondition(!slow.sample(&agent, now: 0))
        try await waitUntil { !slow.working }
        expectRules(slow, agent, now: 0)

        // A completed answer is still provisional until the owner's sample.
        let stale = TeaWorker(permitted: { true })
        precondition(!stale.sample(&agent, now: 0))
        try await waitUntil { !stale.working }
        expectRules(stale, living(evening()), now: 0)
        for delay in [1.5, 10.0] {
            let late = TeaWorker(permitted: { true })
            var clock = living(state)
            precondition(!late.sample(&clock, now: 0))
            try await waitUntil { !late.working }
            for i in 1...Int(delay * 2) { clock.update(Double(i) / 2) }
            expectRules(late, clock, now: delay)
        }
        let revoked = TeaWorker(permitted: { permit.allowed })
        precondition(!revoked.sample(&agent, now: 0))
        try await waitUntil { !revoked.working }
        permit.allowed = false
        precondition(!revoked.sample(&agent, now: 0))
        permit.allowed = true
        expectRules(revoked, agent, now: 0)
    }

    /// Hold the actual detached judge at a barrier. The owner remains free
    /// to stop, pause, lose its permit or expire the request before release.
    private static func cancellation() async throws {
        enum Reason: CaseIterable { case stop, pause, veto, timeout }
        for reason in Reason.allCases {
            let permit = Permit(), started = DispatchSemaphore(value: 0), release = DispatchSemaphore(value: 0)
            let worker = TeaWorker(permitted: { permit.allowed }, judge: { _ in
                started.signal()
                precondition(release.wait(timeout: .now() + 3) == .success)
                precondition(Task.isCancelled)
                return 2
            })
            var agent = living(evening())
            precondition(!worker.sample(&agent, now: 0) && worker.working)
            try await waitUntil { started.wait(timeout: .now()) == .success }
            precondition(!worker.sample(&agent, now: 0) && worker.working)
            switch reason {
            case .stop: worker.stop()
            case .pause: agent.update(0, pausing: true)
            case .veto: permit.allowed = false
            case .timeout: agent.update(1.5)
            }
            let now: Double = reason == .timeout ? 1.5 : 0
            precondition(!worker.sample(&agent, now: now))
            release.signal()
            try await waitUntil { !worker.working }
            permit.allowed = true
            agent.start(now, streets: streets)
            expectRules(worker, agent, now: now)
        }
    }

    private static func dinner() async throws {
        let start = evening(), request = TeaRequest(start)!, slot = TeaWorker.rank(request.options)!
        let expected = request.invitation(label: slot, visit: TeaWorker.rank(request.visits.map(\.input)))!
        let code = expected.signal!
        var ordinary = start
        ordinary.advance(30 * minute, streets: streets)
        precondition(ordinary.neighbourhood.society.invitation?.guest != expected.guest)
        var owner = living(start), projection = living(start)
        let worker = TeaWorker(permitted: { true })
        precondition(!worker.sample(&owner, now: 0) && worker.working)
        try await waitUntil { !worker.working }
        precondition(owner.state == start)
        owner.update(0.5)
        projection.update(0.5)
        precondition(worker.sample(&owner, now: 0.5))
        precondition(owner.state.neighbourhood.society.invitation == expected && owner.state.valid)
        let data = try JSONEncoder().encode(owner.state)
        var restored = try JSONDecoder().decode(VillageState.self, from: data)
        let receipts = restored.advance(89 * minute, streets: streets)
        let before = projection.state
        for bad in [Int.min, -1, code + 10, code - 10, request.day * 10 + 5, Int.max] {
            projection.project(bad)
            precondition(projection.state == before)
        }
        var received = [Receipt]()
        for i in 2...90 {
            let now = Double(i) / 2
            let events = owner.update(now)
            precondition(projection.update(now) == events)
            received += events
            precondition(!worker.sample(&owner, now: now) && !worker.working)
            if i == 27 { // 18:57, the last minute for a projection to catch up
                projection.project(code)
                projection.project(code)
                projection.project(request.day * 10 + (slot + 1) % Invitation.guests.count)
            }
            if i >= 27 { precondition(owner.state == projection.state && owner.state.valid) }
            if i == 30 { precondition(owner.state.neighbourhood.bookings.first?.call == .visit(expected.guest, .tea)) }
            if i == 60 {
                let mark = owner.state.elapsed * 16
                let witnesses = owner.state.neighbourhood.society.memories.events.filter { $0.mark == mark }
                precondition(witnesses.count == 2 && witnesses.allSatisfy { $0.kind == .tea })
            }
        }
        precondition(owner.state == restored && receipts == received)
    }
}
