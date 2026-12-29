import Foundation

/// Delayed messages share a private channel with a real reader and writer.
/// A busy owner alone cannot prove that the right generation is still live.
@main @MainActor
struct OwnerTests {
    enum Failure: Error { case timeout(String), unexpected(String) }
    static var now: Double { ProcessInfo.processInfo.systemUptime }

    static func wait(_ label: String, until ready: () -> Bool) throws {
        let end = now + 3
        while !ready() {
            guard now < end else { throw Failure.timeout(label) }
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
        }
    }

    static func main() {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        do {
            defer { try? FileManager.default.removeItem(at: root) }
            try replay(SceneFile(support: root))
            try shutdown(SceneFile(support: root.appendingPathComponent("Restart")))
        } catch {
            print("Owner test failed", error)
            exit(EXIT_FAILURE)
        }
    }

    static func replay(_ file: SceneFile) throws {
        let channel = "Stillwick.Test." + UUID().uuidString
        let state = VillageState(seed: 31, streets: .east)
        var accepted = [UUID](), released = [UUID](), ready = [UUID](), acks = [UUID]()
        var replies = [SceneEnvelope?]()
        var eligible = true, refused = false
        let owner = ScenePublisher(file: file, channel: channel,
            eligible: { streets in
                if !eligible { refused = true }
                return eligible && streets == .east
            },
            take: { ticket, streets, time in
                accepted.append(ticket)
                return SceneEnvelope(ticket: ticket, issued: time, streets: streets, state: state)
            }, advance: { scene, _, stopping in
                if stopping { released.append(scene.ticket) }
            })
        let signals = SceneSignals(channel: channel, listen: [.ready, .ack]) { signal in
            let kind = signal.kind, ticket = signal.ticket
            if kind == .ready { ready.append(ticket) }
            else { acks.append(ticket) }
        }
        let client = SceneReader(file: file, channel: channel) { replies.append($0) }
        func start(_ count: Int) throws -> UUID {
            client.request(.east)
            try wait("confirmed generation") { replies.count >= count && acks.last == accepted.last }
            guard let scene = replies[count - 1], scene.ticket == accepted.last,
                  accepted.count == count, owner.busy else { throw Failure.unexpected("wrong initial scene") }
            return scene.ticket
        }

        let first = try start(1)
        client.finish()
        try wait("first finish") { released == [first] }
        let active = try start(2)
        let rejected = UUID(), cancelled = UUID()
        eligible = false
        signals.send(.request, rejected, .east)
        try wait("refused while ineligible") { refused }
        eligible = true
        signals.send(.request, rejected, .east)
        signals.send(.request, active, .east)
        signals.send(.request, first, .east)
        signals.send(.finish, cancelled)
        signals.send(.request, cancelled, .east)
        signals.send(.pulse, first, number: 1)
        signals.send(.finish, first)
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.5))
        guard accepted == [first, active], released == [first], ready == accepted,
              replies.count == 2, owner.busy else {
            throw Failure.unexpected("a stale request displaced the active streets")
        }

        client.renew()
        try wait("live generation renewal") { acks == [first, active, active] }
        client.finish()
        try wait("second finish") { released == [first, active] && !owner.busy }
        let next = try start(3)

        // A genuine new host can still replace a lost one without waiting
        // for a finish that might never arrive.
        var latest: SceneEnvelope?
        let replacement = SceneReader(file: file, channel: channel) { latest = $0 }
        replacement.request(.east)
        try wait("new host replaced old reader") { latest != nil && replies.count == 4 && acks.count == 5 }
        guard let last = latest?.ticket, replies[3] == nil, released == [first, active, next],
              acks == [first, active, active, next, last], ready == accepted,
              accepted == [first, active, next, last], owner.busy else {
            throw Failure.unexpected("wrong ticket after replay")
        }
        replacement.finish()
        try wait("fresh finish") { released == accepted && !owner.busy }
        print("Repeated, rejected and retired requests, early finish, live renewal and replacement passed")
    }

    /// Hold the first owner's file queue until it starts closing, then
    /// reopen the very same path through an independent publisher.
    static func shutdown(_ file: SceneFile) throws {
        let channel = "Stillwick.Test." + UUID().uuidString
        let state = VillageState(seed: 37, streets: .east)
        let gate = DispatchQueue(label: "Stillwick.Test.WriteGate")
        let permit = DispatchSemaphore(value: 0)
        gate.async { _ = permit.wait(timeout: .now() + 3) }
        defer { permit.signal() }
        var ready = [UUID]()
        let signals = SceneSignals(channel: channel, listen: [.ready]) { signal in
            let ticket = signal.ticket
            ready.append(ticket)
        }
        func open(_ target: DispatchQueue? = nil) -> ScenePublisher {
            ScenePublisher(file: file, channel: channel, writeTarget: target, eligible: { _ in true },
                take: { ticket, streets, time in
                    SceneEnvelope(ticket: ticket, issued: time, streets: streets, state: state)
                }, advance: { _, _, _ in })
        }

        let old = UUID(), fresh = UUID()
        var original: ScenePublisher? = open(gate)
        signals.send(.request, old, .east)
        try wait("queued first scene") { original?.busy == true }
        // No main-thread callback can release an in-flight write while the
        // owner is draining it. Let a separate worker finish the operation.
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.25) { permit.signal() }
        original?.close()
        original = nil
        let drained = (try? file.read(ticket: old, now: now)) != nil
        let next = open()
        defer { next.close() }
        signals.send(.request, fresh, .east)
        try wait("replacement published") { ready.contains(fresh) }
        permit.signal()
        gate.sync {}
        let current = try? file.read(ticket: fresh, now: now)
        guard current?.state == state else { throw Failure.unexpected("old write replaced the new scene") }
        guard drained, ready == [fresh] else { throw Failure.unexpected("publisher closed with outstanding work") }
        print("Shutdown drained the queued scene before a replacement published to the same path")
    }
}
