import Foundation

/// A private channel and disposable ledger exercise the same worker,
/// cross-process pulse, projection and release as the installed pair.
extension SocialTests {
    private static var now: Double { ProcessInfo.processInfo.systemUptime }
    private static func step() { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.025)) }

    static func relay() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let channel = "Stillwick.SocialTest." + UUID().uuidString
        var state = VillageState(seed: 71, streets: streets)
        let history = state.advance(7 * half, streets: streets)
        try VillageLedger(directory: root).commit(state, events: history)
        let owner = VillageRuntime(source: { nil })
        try owner.activate(support: root, channel: channel, streets: streets,
                           decisionWorker: TeaWorker(permitted: { true })) { $0 == streets }
        let child = Process()
        child.executableURL = URL(fileURLWithPath: CommandLine.arguments[0])
        child.arguments = [root.path, channel]
        try child.run()
        defer { if child.isRunning { child.terminate() } }
        let deadline = now + 9
        while now < deadline && (child.isRunning || owner.reserved) { step() }
        precondition(!child.isRunning && child.terminationStatus == 0 && !owner.reserved)
        let data = try Data(contentsOf: root.appendingPathComponent("projection.json"))
        var shown = try JSONDecoder().decode(VillageState.self, from: data)
        let stopped = owner.state
        let decision = stopped.stories.pending
        precondition(shown.valid && shown.stories.pending == decision && decision != nil)
        owner.close()
        var restored = try VillageLedger(directory: root).restore()!
        precondition(restored == stopped && restored.valid)
        let settlement = 9 * half
        restored.advance(settlement - restored.elapsed, streets: streets)
        shown.advance(settlement - shown.elapsed, streets: streets)
        precondition(restored == shown && restored.valid && shown.stories.history.last?.learned == true)
        print("Independent owner and saver agreed on the visit after dismissal and reopening")
    }

    static func projection(_ root: URL, channel: String) throws {
        let view = VillageRuntime { (SceneFile(support: root), channel) }
        view.present(streets, now: now)
        let deadline = now + 6
        while now < deadline {
            step()
            view.renew()
            view.sample(now)
            if view.state.stories.pending != nil { break }
        }
        precondition(view.playing && view.projection && view.state.stories.pending != nil)
        let snapshot = view.state
        view.rest(now)
        try JSONEncoder().encode(snapshot).write(to: root.appendingPathComponent("projection.json"))
    }
}
