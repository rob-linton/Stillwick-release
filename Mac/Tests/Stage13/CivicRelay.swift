import Foundation

/// A private channel and disposable ledger exercise the same worker,
/// cross-process pulse, projection and release as the installed pair.
extension CivicTests {
    private static var now: Double { ProcessInfo.processInfo.systemUptime }
    private static func step() { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.025)) }

    static func relay() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let channel = "Stillwick.CivicTest." + UUID().uuidString
        var state = VillageState(seed: 71, streets: streets)
        state.setPace(.generations)
        var history = [Receipt]()
        while state.elapsed < 48*half*60 {
            history += state.advance(half, streets: streets)
            if let request = PlaceRequest(state), PlaceFeatures.rank(request.options) != nil { break }
        }
        precondition(PlaceRequest(state) != nil)
        try VillageLedger(directory: root).commit(state, events: history)
        let owner = VillageRuntime(source: { nil })
        try owner.activate(support: root, channel: channel, streets: streets,
                           decisionWorker: TeaWorker(permitted: { true })) { $0 == streets }
        owner.saverOverlays = SaverOverlays(welcome: false, everyDisplay: false, meterEveryDisplay: true)
        precondition(owner.performance == AIPerformance())
        var updates = [AIPerformance?]()
        owner.performanceChanged = { updates.append($0) }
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
        let decision = stopped.places.pending
        precondition(shown.valid && shown.places.pending == decision && decision != nil)
        let timing = try String(contentsOf: root.appendingPathComponent("timing"), encoding: .utf8)
        precondition(updates == [owner.performance] && owner.performance?.count == 1)
        precondition(timing == "\(owner.performance!.lastText!) \(owner.performance!.reading.busyMicroseconds)")
        let measured = owner.performance
        owner.localInvitations = false
        precondition(owner.performance == AIPerformance(enabled: false))
        owner.localInvitations = true
        precondition(updates == [measured, AIPerformance(enabled: false), measured])
        owner.performanceChanged = nil
        owner.close()
        precondition(owner.performance == nil)
        var restored = try VillageLedger(directory: root).restore()!
        precondition(restored == stopped && restored.valid)
        let settlement = state.elapsed + half
        restored.advance(settlement - restored.elapsed, streets: streets)
        shown.advance(settlement - shown.elapsed, streets: streets)
        precondition(restored == shown && restored.valid && shown.places.lastVisit?.learned == true)
        print("Independent owner and saver agreed on a local landmark choice after dismissal and reopening")
    }

    static func projection(_ root: URL, channel: String) throws {
        let view = VillageRuntime { (SceneFile(support: root), channel) }
        view.present(streets, now: now)
        let deadline = now + 6
        while now < deadline {
            step()
            view.renew()
            view.sample(now)
            if view.state.places.pending != nil && view.reading?.lastText != nil { break }
        }
        precondition(view.playing && view.projection && view.state.places.pending != nil)
        precondition(view.saverOverlays == SaverOverlays(welcome: false, everyDisplay: false, meterEveryDisplay: true))
        let snapshot = view.state
        let timing = "\(view.reading!.lastText!) \(view.reading!.busyMicroseconds)"
        view.rest(now)
        precondition(view.reading == nil && view.performance == nil && view.saverOverlays == nil)
        try timing.write(to: root.appendingPathComponent("timing"), atomically: true, encoding: .utf8)
        try JSONEncoder().encode(snapshot).write(to: root.appendingPathComponent("projection.json"))
    }
}
