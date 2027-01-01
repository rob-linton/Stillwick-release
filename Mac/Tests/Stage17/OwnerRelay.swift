import Foundation

/// Exercise the actual owner clock, persistence and saver process with every
/// overlay hidden. Only the model and hardware admission are substituted.
@main @MainActor
enum OwnerRelay {
    private static let streets = District([.market, .east])
    private static var now: Double { ProcessInfo.processInfo.systemUptime }
    private static func step() { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.02)) }

    private static let mock = #"""
    import json, sys
    def reply(i, phase, output, **fields):
        print(json.dumps(dict(id=i, phase=phase, memoryMB=42, input=120 if i else 0,
                             output=output, tenthsPerSecond=80, milliseconds=100, **fields)), flush=True)
    reply(0, "ready", 0)
    for line in sys.stdin:
        row = json.loads(line)
        assert row["reflection"] and len(row["options"]) >= 2
        reply(row["id"], "thinking", 4)
        reply(row["id"], "ready", 8, choice=0, aim="connect")
    """#

    static func main() throws {
        if CommandLine.arguments.count == 3 {
            try project(URL(fileURLWithPath: CommandLine.arguments[1]), channel: CommandLine.arguments[2])
            return
        }
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        let channel = "Stillwick.OwnerRelay." + UUID().uuidString
        var initial = VillageState(seed: 71, streets: streets)
        initial.setPace(.generations)
        try VillageLedger(directory: root).commit(initial, events: [])
        let script = root.appendingPathComponent("test.py")
        try mock.write(to: script, atomically: true, encoding: .utf8)
        let engine = LanguageEngine(LanguageModel(size: 14, python: URL(fileURLWithPath: "/usr/bin/python3"),
                                                  script: script, weights: root))
        let meter = IntentionMeter { preconditionFailure("Hidden meter dispatched GPU work") }
        let worker = TeaWorker(planning: true, meter: meter, resources: StrategicPlanning(language: engine),
                               permitted: { true }, load: { 0.25 })
        let owner = VillageRuntime { nil }
        owner.saverOverlays = SaverOverlays(welcome: false, journal: false, meter: false)
        try owner.activate(support: root, channel: channel, streets: streets, decisionWorker: worker) { $0 == streets }
        let reader = Process()
        reader.executableURL = URL(fileURLWithPath: CommandLine.arguments[0])
        reader.arguments = [root.path, channel]
        try reader.run()
        defer { if reader.isRunning { reader.terminate() } }
        let end = now + 10
        while now < end && (reader.isRunning || owner.reserved) { step() }
        precondition(!reader.isRunning && reader.terminationStatus == 0 && !owner.reserved && owner.failure == nil)
        precondition(worker.performance.reading.cognition?.runs == 1 && engine.reading.phase == "paused")
        let stopped = owner.state
        owner.close()

        var restored = try VillageLedger(directory: root).restore()!
        let data = try Data(contentsOf: root.appendingPathComponent("projection.json"))
        var shown = try JSONDecoder().decode(VillageState.self, from: data)
        precondition(restored == stopped && restored.valid && shown.valid)
        precondition(shown.reflections.count == 1 && shown.reflections == restored.reflections)
        // The owner receives dismissal slightly after the saver stops.
        // Compare both clocks at the next common village boundary.
        let boundary = NeighbourShift.midpoint
        precondition(shown.elapsed < boundary && restored.elapsed < boundary)
        shown.advance(boundary - shown.elapsed, streets: streets)
        restored.advance(boundary - restored.elapsed, streets: streets)
        precondition(shown == restored && restored.valid)
        print("Hidden overlays, owner inference, independent saver and reopened ledger agreed on one reflection")
    }

    private static func project(_ root: URL, channel: String) throws {
        let view = VillageRuntime { (SceneFile(support: root), channel) }
        view.present(streets, now: now)
        let end = now + 8
        while now < end && view.state.reflections.isEmpty {
            step()
            view.renew()
            view.sample(now)
            precondition(view.reading == nil)
        }
        precondition(view.playing && view.projection && view.saverOverlays?.meter == false)
        let snapshot = view.state
        precondition(snapshot.reflections.count == 1)
        view.rest(now)
        try JSONEncoder().encode(snapshot).write(to: root.appendingPathComponent("projection.json"))
    }
}
