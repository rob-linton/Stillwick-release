import Foundation

/// A ticket is shared by many renewals. A delayed copy from the previous
/// half-second must not extend the reservation on either side.
@main @MainActor
struct RenewalTests {
    enum Failure: Error { case timeout, scene }
    static var now: Double { ProcessInfo.processInfo.systemUptime }

    static func wait(until ready: () -> Bool) throws {
        let end = now + 3
        while !ready() {
            guard now < end else { throw Failure.timeout }
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
        }
    }

    static func pause(_ seconds: Double) {
        let end = now + seconds
        while now < end {
            RunLoop.main.run(until: Date(timeIntervalSinceNow: min(0.01, end - now)))
        }
    }

    static func duplicatePulse(_ file: SceneFile) throws -> Bool {
        let channel = "Stillwick.Test." + UUID().uuidString
        let state = VillageState(seed: 71, streets: .east)
        let ticket = UUID()
        var pulses = [Double](), end = 0.0
        let owner = ScenePublisher(file: file, channel: channel, eligible: { $0 == .east },
            take: { SceneEnvelope(ticket: $0, issued: $2, streets: $1, state: state) },
            advance: { _, time, stopping in
                if stopping { end = time }
                else { pulses.append(time) }
            })
        let reading = AIReading(enabled: true, microseconds: 17)
        owner.reading = { reading }
        var ready = false, replies = 0, readings = [AIReading]()
        let observer = SceneSignals(channel: channel, listen: [.ready, .ack, .performance]) { signal in
            let kind = signal.kind, token = signal.ticket
            guard token == ticket else { return }
            if kind == .ready { ready = true }
            if kind == .ack { replies += 1 }
            if let value = signal.reading { readings.append(value) }
        }
        // The previous wire format has no counters. A mixed pair of
        // builds must stay still without ever reserving the owner.
        DistributedNotificationCenter.default().postNotificationName(
            Notification.Name(channel + ".request"), object: "\(ticket.uuidString).1",
            userInfo: nil, deliverImmediately: true)
        pause(0.15)
        guard !ready, !owner.busy else { throw Failure.scene }
        observer.send(.request, ticket, .east)
        try wait { ready }
        observer.send(.pulse, ticket, number: 1)
        try wait { replies == 1 }
        let first = pulses.first
        pause(0.15)
        observer.send(.pulse, ticket, number: 1)
        observer.send(.pulse, ticket, number: 3)
        pause(0.15)
        guard pulses.count == 1, replies == 1, pulses.first == first else { throw Failure.scene }
        observer.send(.pulse, ticket, number: 2)
        try wait { replies == 2 }
        pause(0.1)
        observer.send(.pulse, ticket, number: 1)
        pause(0.1)
        owner.close()
        let passed = pulses.count == 2 && replies == 2 && end == pulses.last && readings == [reading]
        print("Duplicate pulse ignored", passed, "updates", pulses.count, "replies", replies)
        return passed
    }

    static func duplicateAck(_ file: SceneFile) throws -> Bool {
        let channel = "Stillwick.Test." + UUID().uuidString
        let state = VillageState(seed: 71, streets: .east)
        var replies = [SceneEnvelope?]()
        var expired: Double?
        let reader = SceneReader(file: file, channel: channel) {
            if $0 == nil { expired = now }
            replies.append($0)
        }
        var request: UUID?, pulses = 0, requests = [UInt64]()
        let observer = SceneSignals(channel: channel, listen: [.request, .pulse, .repeatAck]) { signal in
            let kind = signal.kind, token = signal.ticket
            if kind == .request { request = token }
            if kind == .pulse && token == request { pulses += 1 }
            if kind == .repeatAck && token == request { requests.append(signal.number) }
        }
        reader.request(.east)
        try wait { request != nil }
        guard let ticket = request else { throw Failure.scene }
        let scene = SceneEnvelope(ticket: ticket, issued: now, streets: .east, state: state)
        try file.publish(scene)
        observer.send(.ready, ticket)
        try wait { pulses == 1 }
        let observed = now
        let first = AIReading(enabled: true, microseconds: 9)
        let second = AIReading(enabled: true, microseconds: 5)
        observer.send(.performance, ticket, number: 1, reading: first)
        try wait { reader.reading == first }
        guard replies.isEmpty else { throw Failure.scene }
        observer.send(.ack, ticket, number: 1)
        try wait { replies == [scene] }
        let admitted = now
        // Drive the real renewal threshold on host callbacks. A fixed sleep
        // here would spend part of the lease before we even see pulse two.
        try wait { reader.renew(); return pulses == 2 }
        observer.send(.performance, UUID(), number: 2, reading: first)
        observer.send(.performance, ticket, number: 3, reading: first)
        observer.send(.performance, ticket, number: 2, reading: second)
        try wait { reader.reading == second }
        observer.send(.performance, ticket, number: 1, reading: first)
        observer.send(.performance, ticket, number: 2, reading: first)
        observer.send(.ack, ticket, number: 1)
        observer.send(.ack, ticket, number: 3)
        try wait {
            reader.renew()
            reader.renew() // both panels in the same frame
            return !requests.isEmpty || pulses != 2 || replies.count != 1
        }
        guard pulses == 2, replies == [scene], requests == [2], reader.reading == second else {
            print("Unexpected renewal", pulses, "pulses", replies.count, "deliveries",
                  "repeat requests", requests, "current reading", reader.reading == second,
                  "seconds since admission", now - admitted)
            if let expired {
                print("Lease age at expiry between", expired - observed, "and", expired - scene.issued)
            }
            throw Failure.scene
        }
        // Reply as soon as the request arrives, then leave time for any
        // duplicate to surface. The new pulse must still use this ticket.
        try confirmSecondPulse(observer, ticket, reader)
        reader.renew()
        try wait { pulses >= 3 || replies.count != 1 }
        pause(0.15)
        let passed = pulses == 3 && replies == [scene] && requests == [2] && reader.reading == second
        print("Duplicate acknowledgement ignored", passed, "pulses", pulses)
        reader.finish()
        return passed && reader.reading == nil
    }

    /// A day-one invitation is delivered only when the ack is accepted.
    /// This lets us send exactly one further pulse even on a slow observer.
    static func confirmSecondPulse(_ observer: SceneSignals, _ ticket: UUID, _ reader: SceneReader) throws {
        var received = [Int]()
        reader.invitation = { received.append($0) }
        defer { reader.invitation = nil }
        observer.send(.ack, ticket, number: 2, invitation: 10)
        try wait { !received.isEmpty }
        guard received == [10] else { throw Failure.scene }
    }

    /// The second confirmation is valid but slow. It should renew the
    /// original deadline only to the send time plus one lease lifetime.
    static func delayedAck(_ file: SceneFile) throws -> Bool {
        let channel = "Stillwick.Test." + UUID().uuidString
        let state = VillageState(seed: 71, streets: .east)
        var replies = [SceneEnvelope?](), pulses = [UInt64]()
        let reader = SceneReader(file: file, channel: channel) { replies.append($0) }
        var request: UUID?
        let observer = SceneSignals(channel: channel, listen: [.request, .pulse]) { signal in
            if signal.kind == .request { request = signal.ticket }
            if signal.kind == .pulse && signal.ticket == request { pulses.append(signal.number) }
        }
        reader.request(.east)
        try wait { request != nil }
        guard let ticket = request else { throw Failure.scene }
        let scene = SceneEnvelope(ticket: ticket, issued: now, streets: .east, state: state)
        try file.publish(scene)
        observer.send(.ready, ticket)
        try wait { pulses == [1] }
        observer.send(.ack, ticket, number: 1)
        try wait { replies == [scene] }
        pause(0.6)
        let sent = now
        reader.renew()
        try wait { pulses == [1, 2] }
        pause(0.45)
        reader.renew()
        let reply = now
        try confirmSecondPulse(observer, ticket, reader)

        let expiry = sent + SceneEnvelope.lifetime
        // Past the first deadline but still within the second.
        pause(max(0, expiry - 0.3 - now))
        guard replies == [scene] else { throw Failure.scene }
        pause(max(0, expiry + 0.12 - now))
        reader.renew()
        let passed = replies == [scene, nil] && now < reply + SceneEnvelope.lifetime
        reader.finish()
        print("Delayed acknowledgement expires from pulse time", passed)
        return passed
    }

    static func messages() throws {
        let id = UUID().uuidString
        for invalid in ["", "0", "01", "+1", "-2", "3.1", "18446744073709551616", "987654321098765432100"] {
            guard SceneSignal(.pulse, object: id + "." + invalid) == nil,
                  SceneSignal(.ack, object: id + "." + invalid) == nil,
                  SceneSignal(.repeatAck, object: id + "." + invalid) == nil else { throw Failure.scene }
        }
        guard SceneSignal(.pulse, object: id + ".1")?.number == 1,
              SceneSignal(.ack, object: id + "." + String(UInt64.max))?.number == UInt64.max,
              SceneSignal(.repeatAck, object: id + ".1") == nil,
              SceneSignal(.repeatAck, object: id + ".2")?.number == 2,
              SceneSignal(.finish, object: id + ".1") == nil,
              SceneSignal(.request, object: id + ".7")?.streets.rawValue == 7,
              SceneSignal(.request, object: id + ".4") == nil,
              SceneSignal(.request, object: id + ".8") == nil,
              SceneSignal(.request, object: id + "x1") == nil else { throw Failure.scene }
    }

    static func main() {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        do {
            defer { try? FileManager.default.removeItem(at: directory) }
            try messages()
            let file = SceneFile(support: directory)
            let writer = try duplicatePulse(file)
            let reader = try duplicateAck(file)
            let delayed = try delayedAck(file)
            if !writer || !reader || !delayed { exit(EXIT_FAILURE) }
        } catch {
            print("Renewal check failed", error)
            exit(EXIT_FAILURE)
        }
    }
}
