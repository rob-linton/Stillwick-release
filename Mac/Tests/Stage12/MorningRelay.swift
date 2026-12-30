import Foundation

/// A private channel and disposable ledger exercise the same worker,
/// cross-process pulse, projection and release as the installed pair.
extension MorningTests {
    private static var now: Double { ProcessInfo.processInfo.systemUptime }
    private static func step() { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.025)) }

    static func delayedConfirmation() {
        var owner = VillageState(seed: 71, streets: streets)
        owner.advance(47 * 30, streets: streets)
        let request = GoalRequest(owner)!
        var a = VillageAgent(owner, streets: streets)
        a.start(0, streets: streets)
        precondition(a.accept(request, label: 1))
        let code = a.state.post.pending!.signal
        var projected = owner
        owner = a.state
        owner.advance(13 * 30, streets: streets)
        projected.advance(5 * 30, streets: streets)
        var b = VillageAgent(projected, streets: streets)
        b.start(0, streets: streets)
        let worker = TeaWorker(permitted: { true })
        precondition(!worker.sample(&b, now: 0) && !worker.working)
        b.project(code)
        projected = b.state
        projected.advance(8 * 30, streets: streets)
        precondition(owner.valid && owner == projected && owner.post.goals.first?.learned == true)
    }

    static func relay() throws {
        delayedConfirmation()
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let channel = "Stillwick.MorningTest." + UUID().uuidString
        var state = VillageState(seed: 71, streets: streets)
        let history = state.advance(half, streets: streets)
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
        let decision = stopped.post.pending
        precondition(shown.valid && shown.post.pending == decision && decision != nil)
        owner.close()
        var restored = try VillageLedger(directory: root).restore()!
        precondition(restored == stopped && restored.valid)
        let settlement = 2 * half
        restored.advance(settlement - restored.elapsed, streets: streets)
        shown.advance(settlement - shown.elapsed, streets: streets)
        precondition(restored == shown && restored.valid && shown.post.goals.last?.learned == true)
        print("Independent owner and saver agreed on the morning plan after dismissal and reopening")
    }

    static func projection(_ root: URL, channel: String) throws {
        let view = VillageRuntime { (SceneFile(support: root), channel) }
        view.present(streets, now: now)
        let deadline = now + 6
        while now < deadline {
            step()
            view.renew()
            view.sample(now)
            if view.state.post.pending != nil { break }
        }
        precondition(view.playing && view.projection && view.state.post.pending != nil)
        let snapshot = view.state
        view.rest(now)
        try JSONEncoder().encode(snapshot).write(to: root.appendingPathComponent("projection.json"))
    }
}
