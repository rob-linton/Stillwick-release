import Foundation

/// The test executable launches a second copy as the read-only saver.
/// Only the parent owns a VillageStore. Each run gets its own channel and
/// scratch directory, independent of any actual desktop or saver session.
@main @MainActor
struct HandoffTests {
    enum Failure: Error { case timeout(String), child(Int32), invalidReply }
    static let streets = District([.west, .market, .east])
    static var now: Double { ProcessInfo.processInfo.systemUptime }

    static func wait(_ name: String, timeout: Double = 3, until: () -> Bool) throws {
        let deadline = now + timeout
        while !until() {
            guard now < deadline else { throw Failure.timeout(name) }
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.02))
        }
    }

    static func child(_ args: [String]) throws {
        guard args.count == 5, ["disconnect", "finish"].contains(args[1]),
              let data = Data(base64Encoded: args[4]) else { throw Failure.invalidReply }
        let file = SceneFile(support: URL(fileURLWithPath: args[2]))
        let expected = try JSONDecoder().decode(VillageState.self, from: data)
        var replies = [SceneEnvelope?]()
        var acknowledgements = [UUID]()
        let signals = SceneSignals(channel: args[3], listen: [.ack]) { signal in
            let ticket = signal.ticket
            acknowledgements.append(ticket)
        }
        let reader = SceneReader(file: file, channel: args[3]) { replies.append($0) }
        reader.request(streets)
        try wait("child read") { !replies.isEmpty }
        guard let scene = replies[0], scene.state == expected, scene.streets == streets
        else { throw Failure.invalidReply }
        try wait("first acknowledgement") { acknowledgements == [scene.ticket] }
        if args[1] == "disconnect" { return }

        signals.send(.ready, scene.ticket)
        signals.send(.revoke, UUID())
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.5))
        reader.renew()
        try wait("renewal acknowledgement") { acknowledgements == [scene.ticket, scene.ticket] }
        reader.finish()
        // A late callback must neither resume a stopped reader nor advance
        // the writer for a ticket whose view already went away.
        signals.send(.ready, scene.ticket)
        signals.send(.pulse, scene.ticket, number: 1)
        signals.send(.revoke, scene.ticket)
        reader.renew()
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.12))
        guard replies.count == 1 else { throw Failure.invalidReply }
    }

    static func launch(_ mode: String, _ root: URL, _ channel: String, _ state: VillageState) throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: CommandLine.arguments[0])
        process.arguments = [mode, root.path, channel, try JSONEncoder().encode(state).base64EncodedString()]
        try process.run()
        defer { if process.isRunning { process.terminate() } }
        try wait(mode, timeout: 6) { !process.isRunning }
        guard process.terminationStatus == 0 else { throw Failure.child(process.terminationStatus) }
    }

    static func exchange(_ root: URL) throws -> VillageState {
        let store = try VillageStore(support: root)
        var state = try store.restore(streets: streets)
        // Start just before the pickup. The first renewal crosses the
        // transfer, so a duplicate pulse or replay must not mint more rolls.
        let events = state.advance(state.schedule.take - 10, streets: streets)
        precondition(events.map(\.event) == [.offered] && state.goods.stool == 4)
        var failed = false
        store.save(state, events) { failed = true }
        store.flush()
        var agent = VillageAgent(state, streets: streets)
        var pulses = 0, stops = 0, checkpoint = 0
        var journal = [Receipt]()
        let channel = "Stillwick.Test." + UUID().uuidString
        let publisher = ScenePublisher(file: SceneFile(support: root), channel: channel,
            eligible: { $0 == streets },
            take: { ticket, layout, timestamp in
                SceneEnvelope(ticket: ticket, issued: timestamp, streets: layout, state: agent.state)
            },
            advance: { scene, timestamp, stopping in
                if !agent.clock.living { agent.start(scene.issued, streets: scene.streets) }
                let changes = agent.update(timestamp, pausing: stopping)
                journal += changes
                store.save(agent.state, changes) { failed = true }
                if stopping { stops += 1 }
                else {
                    pulses += 1
                    checkpoint = agent.state.elapsed
                }
            })
        // A posted request by itself earns no time. Even an eligible
        // request must be confirmed by a reader after the file is ready.
        var offered = [UUID]()
        let hints = SceneSignals(channel: channel, listen: [.ready]) { offered.append($0.ticket) }
        let unclaimed = UUID()
        hints.send(.request, UUID(), .marketHidden)
        hints.send(.request, UUID(), .west)
        hints.send(.request, unclaimed, streets)
        try wait("unclaimed scene") { offered == [unclaimed] }
        publisher.revoke()
        hints.send(.pulse, unclaimed, number: 1)
        precondition(!publisher.busy && pulses == 0 && stops == 0)

        try launch("finish", root, channel, agent.state)
        try wait("finish") { !publisher.busy && stops == 1 }
        precondition(pulses == 2 && !agent.clock.living)
        precondition(journal.map(\.event) == [.received] && agent.state.goods.forge == 4)

        // The second reader exits without a stop. Expiry must freeze the
        // world at its last confirmed tick, excluding the timeout itself.
        try launch("disconnect", root, channel, agent.state)
        var fallbacks = [SceneEnvelope?]()
        let orphan = SceneReader(file: SceneFile(support: root), channel: channel + ".missing") {
            fallbacks.append($0)
        }
        orphan.request(streets)
        try expiredSignals(root, agent.state)
        try wait("expiry") {
            orphan.renew()
            return !publisher.busy && stops == 2 && !fallbacks.isEmpty
        }
        precondition(fallbacks == [nil])
        precondition(pulses == 3 && !agent.clock.living && agent.state.elapsed == checkpoint)
        store.flush()
        let saved = try store.restore(streets: streets)
        precondition(!failed && saved == agent.state)

        // A stale queued write must fence later saves until the owner reloads.
        store.save(state, []) { failed = true }
        var later = saved
        later.advance(1, streets: streets)
        store.save(later, []) { preconditionFailure("Write queue reported a failure twice") }
        store.flush()
        try wait("stale write callback") { failed }
        return saved
    }

    /// A delayed signal can beat the host's next renew callback. Exercise
    /// both the initial request and a confirmed read during the same timeout.
    static func expiredSignals(_ root: URL, _ state: VillageState) throws {
        let channel = "Stillwick.Test." + UUID().uuidString
        let file = SceneFile(support: root.appendingPathComponent("Deadline"))
        var tokens = [Int: UUID](), pulses = [UUID]()
        let signals = SceneSignals(channel: channel, listen: [.request, .pulse]) { signal in
            let kind = signal.kind, ticket = signal.ticket, layout = signal.streets
            if kind == .request { tokens[layout.rawValue] = ticket }
            else { pulses.append(ticket) }
        }
        var active = [SceneEnvelope?](), pending = [SceneEnvelope?](), unconfirmed = [SceneEnvelope?]()
        let walking = SceneReader(file: file, channel: channel) { active.append($0) }
        let waiting = SceneReader(file: file, channel: channel) { pending.append($0) }
        let silent = SceneReader(file: file, channel: channel) { unconfirmed.append($0) }
        walking.request(.east)
        waiting.request(.west)
        silent.request([])
        try wait("deadline requests") { tokens.count == 3 }
        let first = SceneEnvelope(ticket: tokens[District.east.rawValue]!, issued: now, streets: .east, state: state)
        try file.publish(first)
        signals.send(.ready, first.ticket)
        try wait("initial pulse") { pulses == [first.ticket] }
        precondition(active.isEmpty)
        signals.send(.ack, first.ticket, number: 1)
        try wait("confirmed first read") { active == [first] }

        // Withhold the real acknowledgement. A stray one before the read
        // cannot authorise playback. No foreground timer drives renewals.
        let held = SceneEnvelope(ticket: tokens[0]!, issued: now, streets: [], state: state)
        signals.send(.ack, held.ticket, number: 1)
        try file.publish(held)
        signals.send(.ready, held.ticket)
        try wait("unconfirmed read") { pulses == [first.ticket, held.ticket] }
        precondition(unconfirmed.isEmpty)

        // The second file is fresh, but the request for it has expired.
        try wait("expiry without host callbacks") {
            active == [first, nil] && pending == [nil] && unconfirmed == [nil]
        }
        let late = SceneEnvelope(ticket: tokens[District.west.rawValue]!, issued: now, streets: .west, state: state)
        try file.publish(late)
        signals.send(.ack, first.ticket, number: 1)
        signals.send(.ready, late.ticket)
        signals.send(.ack, held.ticket, number: 1)
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
        walking.renew()
        waiting.renew()
        silent.renew()
        precondition(active == [first, nil] && pending == [nil] && unconfirmed == [nil])
        precondition(pulses == [first.ticket, held.ticket])
    }

    static func lateReplies(_ root: URL, _ state: VillageState) throws {
        let channel = "Stillwick.Test." + UUID().uuidString
        let file = SceneFile(support: root)
        var requests = [UUID](), layouts = [District](), replies = [SceneEnvelope?]()
        var pulses = [UUID]()
        let signals = SceneSignals(channel: channel, listen: [.request, .pulse]) { signal in
            let kind = signal.kind, ticket = signal.ticket, layout = signal.streets
            if kind == .pulse { pulses.append(ticket); return }
            requests.append(ticket)
            layouts.append(layout)
        }
        let reader = SceneReader(file: file, channel: channel) { replies.append($0) }
        reader.request(streets)
        try wait("first request") { requests.count == 1 }
        try file.publish(SceneEnvelope(ticket: requests[0], issued: now - 5, streets: streets, state: state))
        signals.send(.ready, requests[0])
        try wait("expired reply") { !replies.isEmpty }
        precondition(replies == [nil])

        reader.request(District([.west]))
        try wait("second request") { requests.count == 2 }
        reader.finish()
        let wings = District([.west, .east])
        reader.request(wings)
        try wait("third request") { requests.count == 3 }
        precondition(layouts == [streets, District([.west]), wings])
        let fresh = SceneEnvelope(ticket: requests[2], issued: now, streets: wings, state: state)
        try file.publish(fresh)
        signals.send(.ready, requests[1])
        signals.send(.revoke, requests[1])
        signals.send(.ready, fresh.ticket)
        try wait("fresh pulse") { pulses == [fresh.ticket] }
        precondition(replies == [nil])
        signals.send(.ack, fresh.ticket, number: 1)
        try wait("fresh reply") { replies.count >= 2 }
        precondition(replies == [nil, fresh])
        signals.send(.revoke, fresh.ticket)
        try wait("revocation") { replies.count == 3 }
        precondition(replies.last! == nil)
    }

    static func run() throws {
        if CommandLine.arguments.count > 1 { return try child(CommandLine.arguments) }
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let saved = try exchange(root)
        let reopened = try VillageStore(support: root).restore(streets: streets)
        precondition(reopened == saved && reopened.valid)
        try lateReplies(root, saved)
        print("Two-process handoff, renewal, stop, expiry, restart, stale and late replies passed")
    }

    static func main() {
        do { try run() }
        catch {
            print("Handoff test failed", error)
            exit(1)
        }
    }
}
