import Foundation

/// One continuous minute on the owner's existing sample cadence. Only use
/// seed 71. Do not combine this hardware check with the migration fixture.
@main @MainActor
enum ReflectionTrial {
    static let streets = District([.market, .east])
    static var now: Double { ProcessInfo.processInfo.systemUptime }

    static func main() async throws {
        let env = ProcessInfo.processInfo.environment
        let script = URL(fileURLWithPath: env["STILLWICK_SCRIPT"] ?? "Mac/Language/infer.py")
        let mode: LanguageMode = env["STILLWICK_TEST_LLM"] == "8" ? .compact : .full
        guard let model = LanguageModel.installed(mode, script: script) else { fatalError("Install the selected model first") }
        let engine = LanguageEngine(model)
        let worker = TeaWorker(planning: true, meter: IntentionMeter(),
                               resources: StrategicPlanning(language: engine), permitted: { PowerPolicy.permitsMotion })
        defer { worker.stop() }
        var initial = VillageState(seed: 71, streets: streets)
        initial.setPace(.generations)
        for _ in 0..<96 {
            initial.advance(NeighbourShift.midpoint, streets: streets)
            if initial.date.minute == 0 && CognitionOpportunity.candidates(in: initial).first?.kind == .exchange { break }
        }
        guard PowerPolicy.permitsMotion else { fatalError("Plug in and check power policy") }
        let load = now
        engine.prepare()
        while engine.reading.phase == "loading" && now - load < 32 {
            try await Task.sleep(nanoseconds: 50_000_000)
        }
        precondition(engine.reading.phase == "ready")
        print(model.name, "load seconds", now-load, "start hour", initial.date.hour)
        var owner = VillageAgent(initial, streets: streets)
        let start = now
        owner.start(start, streets: streets)
        var count = 0, live = 0
        var last: AIReading?
        while now - start < 60 {
            let instant = now
            owner.update(instant)
            _ = worker.sample(&owner, now: instant)
            let reading = worker.saverReading(owner.state)
            let telemetry = reading.cognition!
            let modelSample = reading.language!
            if modelSample.phase == "thinking" { live += 1 }
            if count < telemetry.runs {
                count = telemetry.runs
                print("Finished at", Int(instant - start), "s", telemetry.subject,
                      modelSample.output, "tokens", modelSample.milliseconds, "ms",
                      Double(modelSample.tenthsPerSecond) / 10, "tokens/s", modelSample.memoryMB, "MiB peak")
            }
            last = reading
            try await Task.sleep(nanoseconds: 450_000_000)
        }
        let town = owner.state
        print("60 s", count, "finished,", live, "live readings,", last!.cognition!.activePercent,
              "% in LLM requests. Accepted", town.reflections.map { $0.kind.rawValue }, "and", town.thoughts.count, "plans")
        precondition(town.valid && live > 0 && !town.reflections.isEmpty && count >= 2)
        // Move just the test clock to evening, then evaluate one real night job.
        var evening = town
        for _ in 0..<48 {
            evening.advance(NeighbourShift.midpoint - evening.elapsed % NeighbourShift.midpoint, streets: streets)
            if evening.date.hour >= 19, CognitionOpportunity.candidates(in: evening).first?.kind == .consolidation { break }
        }
        let job = CognitionOpportunity.candidates(in: evening).first!
        precondition(job.kind == .consolidation && PowerPolicy.permitsMotion)
        let answer = await engine.reflect(job, subject: job.kind.title, revision: evening.neighbourhood.revision,
                                          deadline: now + CognitionBudget.maximumWindow)!
        let record = job.makeRecord(in: evening, choice: answer.choice, aim: answer.aim, model: answer.model)!
        precondition(evening.applyReflection(record) && evening.valid)
        print("Night", record.stance.rawValue, engine.reading.output, "tokens", engine.reading.milliseconds, "ms")
    }
}
