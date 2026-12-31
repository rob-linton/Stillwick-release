import Foundation

/// Uses the real pipe, scheduler and acceptance path with a private test
/// process. No installed weights, desktop, live save or GPU is required.
@main @MainActor
enum SchedulerTests {
    static let streets = District([.market, .east])
    static let mock = #"""
    import json, sys, time
    def reply(id, phase, **fields):
        print(json.dumps(dict(id=id, phase=phase, memoryMB=42, activeMB=39, input=160 if id else 0,
              tenthsPerSecond=163 if id else 0, milliseconds=100 if id else 0, **fields)), flush=True)
    reply(0, "ready", output=0)
    for line in sys.stdin:
        row=json.loads(line)
        assert 30 <= row["tokens"] <= 128 and 0 < row["budgetMillis"] <= 13000
        assert len(row["options"]) >= 2
        reply(row["id"], "thinking", output=4)
        time.sleep(0.75)
        reply(row["id"], "ready", output=8, choice=0, aim="connect")
    """#

    static func main() async throws {
        measurement()
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: directory) }
        let script = directory.appendingPathComponent("test.py")
        try mock.write(to: script, atomically: true, encoding: .utf8)
        let model = LanguageModel(size: 14, python: URL(fileURLWithPath: "/usr/bin/python3"),
                                  script: script, weights: directory)
        let engine = LanguageEngine(model)
        let worker = TeaWorker(planning: true, resources: StrategicPlanning(language: engine),
                               permitted: { true }, load: { 0.25 })
        defer { worker.stop() }
        let original = VillageState(seed: 71, streets: streets)
        var agent = VillageAgent(original, streets: streets)
        var instant = 0.0
        agent.start(instant, streets: streets)
        func tick() {
            instant += 0.02
            agent.update(instant)
            _ = worker.sample(&agent, now: instant)
        }
        func wait(_ condition: () -> Bool) async throws {
            for _ in 0..<400 {
                tick()
                if condition() { return }
                try await Task.sleep(nanoseconds: 15_000_000)
            }
            preconditionFailure("Model test timed out")
        }

        try await wait { engine.reading.phase == "thinking" }
        let live = worker.performance.reading
        precondition(live.cognition?.status == "Thinking" && live.cognition?.subject.isEmpty == false)
        try await wait { agent.state.reflections.count == 1 }
        precondition(worker.performance.reading.cognition?.runs == 1)
        precondition(worker.performance.reading.cognition?.pending == 0)
        precondition(agent.state.valid && agent.state.thoughts.isEmpty)
        let first = agent.state.reflections[0]
        var projection = VillageAgent(original, streets: streets)
        projection.start(0, streets: streets)
        projection.projectReflection(first)
        precondition(projection.state.reflections.isEmpty)
        projection.update(instant + 0.001)
        projection.projectReflection(first)
        precondition(projection.state.reflections == [first])
        for _ in 0..<20 { tick() }
        precondition(!worker.working && agent.state.reflections == [first])
        worker.stop()
        precondition(engine.reading.phase == "paused")
        let scheduler = CognitionScheduler()
        scheduler.maintain(agent.state, engine: engine, permitted: { false })
        precondition(!scheduler.sample(&agent, engine: engine, reserved: false, remaining: 42, permitted: { false }))
        precondition(!scheduler.working && engine.reading.phase == "paused")

        // A new worker may not double-commit the same opportunity on resume.
        let resumed = TeaWorker(planning: true, resources: StrategicPlanning(language: engine), permitted: { true }, load: { 0.25 })
        _ = resumed.sample(&agent, now: instant)
        precondition(!resumed.working)
        resumed.stop()
        agent = VillageAgent(original, streets: streets)
        agent.start(instant, streets: streets)
        final class Admission { var allowed = true }
        let policy = Admission()
        let cancelling = TeaWorker(planning: true, resources: StrategicPlanning(language: engine),
                                   permitted: { policy.allowed }, load: { 0.25 })
        for _ in 0..<400 {
            _ = cancelling.sample(&agent, now: instant)
            if engine.reading.phase == "thinking" { break }
            try await Task.sleep(nanoseconds: 15_000_000)
        }
        precondition(engine.reading.phase == "thinking")
        policy.allowed = false
        try await Task.sleep(nanoseconds: 420_000_000)
        _ = cancelling.sample(&agent, now: instant)
        try await Task.sleep(nanoseconds: 410_000_000)
        _ = cancelling.sample(&agent, now: instant)
        precondition(!cancelling.working && engine.reading.phase == "paused" && agent.state.reflections.isEmpty)
        print("Scheduler live → applied, replay, duplicate suppression, power veto, cancellation and resume passed")
    }

    static func measurement() {
        typealias Budget = CognitionBudget
        precondition(Budget.reflectionWindow(tick: 0, remaining: 42) == 12.5)
        precondition(Budget.reflectionWindow(tick: 0, remaining: 5) == nil)
        precondition(Budget.reflectionWindow(tick: 700, remaining: 42) == nil)
        precondition(Budget.tokens(size: 14, seconds: 6, reflective: true, night: false) == 45)
        precondition(Budget.tokens(size: 8, seconds: 12, reflective: true, night: true) == 128)
        precondition(Budget.tokens(size: 14, seconds: 12, reflective: true, night: true, previousRate: 170) == 128)
        precondition(Budget.tokens(size: 14, seconds: 12, reflective: true, night: false, previousRate: 90) == 81)
        var usage = InferenceTelemetry()
        func sample(_ time: Double, day: Int = 1) -> CognitionTelemetry {
            usage.snapshot(at: time, day: day, status: "Waiting", pending: 2)
        }
        usage.begin(at: 0, subject: "Sharing")
        precondition(sample(6).activePercent == 10 && sample(6).ageSeconds == nil)
        usage.end(at: 12, completedOn: 1)
        usage.begin(at: 60, subject: "Remembering")
        precondition(sample(66).activePercent == 20 && sample(66).ageSeconds == 54)
        usage.end(at: 66)
        precondition(sample(72).activePercent == 10 && sample(72).runs == 1)
        precondition(sample(126, day: 2).runs == 0 && sample(126).activePercent == 0)
        print("Rolling overlap, live, failed and completed requests, day reset and token ceilings passed")
    }
}
