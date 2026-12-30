import Foundation

/// A request to repeat a reply is evidence of neither new time nor a
/// missing pulse. The publisher can only echo its last live renewal.
@main @MainActor
enum RepeatTests {
    enum Failure: Error { case timeout, unexpected }
    static var now: Double { ProcessInfo.processInfo.systemUptime }

    static func wait(_ ready: () -> Bool) throws {
        let end = now + 3
        while !ready() {
            guard now < end else { throw Failure.timeout }
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
        }
    }

    static func main() {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        do {
            try exercise(SceneFile(support: root))
        } catch {
            print("Repeat check failed", error)
            exit(EXIT_FAILURE)
        }
    }

    static func exercise(_ file: SceneFile) throws {
        let state = VillageState(seed: 71, streets: .east)
        let channel = "Stillwick.Test." + UUID().uuidString
        var eligible = true, ready: UUID?
        var updates = [Double](), stops = [Double](), replies = [UInt64]()
        let owner = ScenePublisher(file: file, channel: channel,
            eligible: { eligible && $0 == .east },
            take: { SceneEnvelope(ticket: $0, issued: $2, streets: $1, state: state) },
            advance: { _, time, stopping in
                if stopping { stops.append(time) }
                else { updates.append(time) }
            })
        defer { owner.close() }
        let probe = SceneSignals(channel: channel, listen: [.ready, .ack]) { message in
            if message.kind == .ready { ready = message.ticket }
            else { replies.append(message.number) }
        }
        func begin(_ ticket: UUID) throws {
            replies.removeAll()
            probe.send(.request, ticket, .east)
            try wait { ready == ticket }
            probe.send(.pulse, ticket, number: 1)
            try wait { replies.count == 1 }
            probe.send(.repeatAck, ticket, number: 2)
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.15))
            guard replies == [1] else { throw Failure.unexpected }
            probe.send(.pulse, ticket, number: 2)
            try wait { replies.count == 2 }
            guard replies == [1, 2] else { throw Failure.unexpected }
        }

        let first = UUID()
        try begin(first)
        let confirmed = updates
        guard confirmed.count == 2 else { throw Failure.unexpected }
        let last = confirmed[1]
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.7))
        probe.send(.repeatAck, UUID(), number: 2)
        probe.send(.repeatAck, first, number: 3)
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
        guard replies == [1, 2] else { throw Failure.unexpected }
        for _ in 0..<3 { probe.send(.repeatAck, first, number: 2) }
        try wait { replies.count >= 3 }
        guard owner.busy else { throw Failure.unexpected }
        try wait { !owner.busy }
        // A repeated reply at 0.8 s cannot delay the original expiry or
        // advance the saved tick when that expiry finally arrives.
        guard now - last < SceneEnvelope.lifetime + 0.4, replies == [1, 2, 2],
              updates == confirmed, stops == [last] else { throw Failure.unexpected }

        let next = UUID()
        try begin(next)
        probe.send(.repeatAck, first, number: 2)
        probe.send(.pulse, next, number: 3)
        try wait { replies.count >= 3 }
        probe.send(.repeatAck, next, number: 2)
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.15))
        guard replies == [1, 2, 3], updates.count == 5 else { throw Failure.unexpected }
        eligible = false
        let revoked = now
        probe.send(.repeatAck, next, number: 3)
        try wait { !owner.busy }
        guard now - revoked < 0.6, replies == [1, 2, 3], updates.count == 5,
              stops == [last, updates[4]] else { throw Failure.unexpected }
        print("One live echo, unchanged expiry, missing and stale pulses and loss of eligibility passed")
    }
}
