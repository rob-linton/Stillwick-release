import Foundation

@main @MainActor
enum HelpTests {
    static let hour = NeighbourShift.duration, half = NeighbourShift.midpoint
    static let streets = District(StreetPanel.allCases)

    static func main() async throws {
        let args = CommandLine.arguments
        if args.contains("--benchmark") { benchmark(); return }
        if args.contains("--calendar") { try calendar(); return }
        if args.count == 3 {
            try projection(URL(fileURLWithPath: args[1]), channel: args[2])
            return
        }
        try settlement()
        try memoryPair()
        try replay()
        try relay()
        try await permits()
    }

    static func firstDay() -> VillageState {
        var state = VillageState(seed: 71, streets: streets)
        state.advance(5 * hour + half, streets: streets)
        precondition(state.date.hour == 11 && state.date.minute == 30 && state.valid)
        return state
    }

    static func living(_ state: VillageState) -> VillageAgent {
        var agent = VillageAgent(state, streets: streets)
        agent.start(0, streets: streets)
        return agent
    }

    static func rank(_ plan: HelpPlan) -> Int? {
        HelpFeatures.rank(plan.options.map(\.features))
    }

    /// First call in a new process and repeated rankings. This measures
    /// only the compiled model, excluding dispatch and the power check.
    private static func benchmark() {
        let inputs = HelpRequest(firstDay())!.plan.options.map(\.features)
        var nanos = [UInt64]()
        for _ in 0...100 {
            let start = DispatchTime.now().uptimeNanoseconds
            let result = HelpFeatures.rank(inputs)
            nanos.append(DispatchTime.now().uptimeNanoseconds - start)
            precondition(result == 1)
        }
        print(nanos.map(String.init).joined(separator: " "))
    }

    /// Stock leaves the shelf once. The saved reservation and the
    /// passing pose both span the same half-hour handover.
    private static func settlement() throws {
        let original = firstDay()
        let request = HelpRequest(original)!, label = rank(request.plan)!
        let choice = request.plan.choice(at: label)!
        precondition(choice.recipient == .post && choice.modelled && choice.cartDelayed)
        precondition(request.plan.fallback == nil && HelpFeatures.rank([]) == nil)
        precondition(HelpFeatures.rank([.counter, .counter]) == nil)
        let prefix = UUID().uuidString + "." + String(UInt64.max) + "."
        let token = choice.signal!
        precondition(SceneSignal(.ack, object: prefix + String(token))?.invitation == token)
        precondition(SceneSignal(.request, object: prefix + String(token)) == nil)
        for code in [1_500_000_000, 1_500_000_014, 1_740_000_010, Int.min, Int.max] {
            precondition(HelpChoice.read(code) == nil)
        }
        var agent = living(original)
        agent.project(token + 10) // future day
        agent.project(token - 1)  // merchant is already supplied
        precondition(agent.state == original && !agent.accept(request, label: -1))
        precondition(!agent.accept(request, label: request.plan.options.count))
        precondition(!agent.accept(HelpRequest(firstDay())!, label: label)) // different village
        var asleep = VillageAgent(original, streets: streets)
        precondition(!asleep.accept(request, label: label))
        precondition(agent.accept(request, label: label) && agent.state.valid)
        agent.project(token)
        precondition(agent.state.neighbourhood.society.help == choice)
        precondition(!agent.accept(request, label: 0) && HelpRequest(agent.state) == nil)

        var bad = original
        bad.record(HelpChoice(day: 1, recipient: .post, provider: HelpWeights.version,
                              evidence: [0], cartDelayed: true))
        precondition(!bad.valid)
        bad.advance(half, streets: streets)
        precondition(!bad.valid)
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        var state = agent.state, direct = state
        var history = VillageState(seed: state.seed, streets: streets)
        let receipts = history.advance(state.elapsed, streets: streets)
        try VillageLedger(directory: root).commit(state, events: receipts)
        let market = state.neighbourhood.market
        direct.advance(hour + 1, streets: streets)
        for delta in [half - 1, 1, half - 1, 1, 1] {
            let events = state.advance(delta, streets: streets)
            precondition(state.valid)
            try VillageLedger(directory: root).commit(state, events: events)
            try VillageLedger(directory: root).commit(state, events: events)
            let restored = try VillageLedger(directory: root).restore()!
            precondition(restored == state)
            state = restored
            if state.date.hour == 12 && state.date.minute < 30 {
                precondition(state.neighbourhood.market.loaves == market.loaves - 1)
                precondition(state.neighbourhood.loaves == market.loaves)
                precondition(state.shift(.baker)?.partner == .post && state.shift(.post)?.partner == .baker)
            }
        }
        let after = state.neighbourhood.market
        let facts = state.neighbourhood.trade!.facts.filter { $0.kind == .shared }
        precondition(facts.count == 1 && facts[0].recipient == .post && facts[0].repair == 1)
        precondition(facts[0].tick == state.elapsed - 1 && facts[0].quantity == 1)
        precondition(direct == state && after.loaves == market.loaves - 1)
        precondition(after.homes.portions(.post) == market.homes.portions(.post) + 1)
        precondition(Household.allCases.allSatisfy { after.homes.coins($0) == market.homes.coins($0) })
        let memory = state.neighbourhood.society.memories
        precondition(memory.known(to: .post).contains { $0.kind == .received && $0.other == .baker })
        precondition(memory.known(to: .baker).contains { $0.kind == .helped && $0.other == .post })
        print("Cart delay, reciprocal accounts, duplicate commits and one noon loaf for the carrier passed")
    }

    private static func permits() async throws {
        let initial = firstDay()
        var agent = living(initial)
        final class Permit { var allowed = false }
        let permit = Permit()
        let blocked = TeaWorker(permitted: { permit.allowed })
        precondition(!blocked.sample(&agent, now: 0) && !blocked.working)
        permit.allowed = true
        precondition(!blocked.sample(&agent, now: 0) && !blocked.working)
        for interruption in 0..<4 {
            let worker = TeaWorker(permitted: { permit.allowed })
            precondition(!worker.sample(&agent, now: 0) && worker.working)
            let deadline = ContinuousClock.now + .seconds(3)
            while worker.working {
                precondition(ContinuousClock.now < deadline)
                try await Task.sleep(for: .milliseconds(1))
            }
            if interruption == 0 { permit.allowed = false }
            if interruption == 1 { worker.stop() }
            let now = interruption == 2 ? 2.0 : 0.5
            let changed = worker.sample(&agent, now: now)
            precondition(changed == (interruption == 3) && !worker.working)
            if !changed { precondition(agent.state == initial) }
            permit.allowed = true
        }
        precondition(agent.state.neighbourhood.society.help?.recipient == .post)
        print("Ineligible, revoked, stopped, late and accepted lunch proposals passed")
    }
}
