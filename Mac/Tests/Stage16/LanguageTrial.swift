import Foundation

/// Explicit hardware trial. Generate a gallery recording only from this
/// disposable village. The full planner and the model share the deadline.
@main enum LanguageTrial {
    struct Proof: Encodable {
        let village: VillageState
        let sample: LanguageReading
        let active: LanguageReading?
    }
    static var now: Double { ProcessInfo.processInfo.systemUptime }
    /// Use a private, disposable copy. Never export a recording, a prompt,
    /// or even a resident name from a real backup.
    static func snapshot(_ path: String) throws -> VillageState {
        let source = URL(fileURLWithPath: path).appendingPathComponent("Village.sqlite")
        let copy = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: copy, withIntermediateDirectories: false,
                                                attributes: [.posixPermissions: 0o700])
        defer { try? FileManager.default.removeItem(at: copy) }
        try FileManager.default.copyItem(at: source, to: copy.appendingPathComponent("Village.sqlite"))
        return try VillageLedger(directory: copy).restore()!
    }

    static func main() async throws {
        let environment = ProcessInfo.processInfo.environment
        let mode: LanguageMode = environment["STILLWICK_TEST_LLM"] == "8" ? .compact : .full
        let script = URL(fileURLWithPath: environment["STILLWICK_SCRIPT"] ?? "Mac/Language/infer.py")
        guard let model = LanguageModel.installed(mode, script: script) else { fatalError("Install the requested model") }
        let engine = LanguageEngine(model)
        defer { engine.stop() }
        let resources = StrategicPlanning(language: engine)
        let start = now
        engine.prepare()
        while engine.reading.phase == "loading", now - start < 32 { try await Task.sleep(nanoseconds: 50_000_000) }
        print(model.name, "load", now-start, engine.reading)
        precondition(engine.reading.phase == "ready")
        let streets = District([.market, .east])
        let backup = environment["STILLWICK_TRIAL_COPY"]
        var state = try backup.map(snapshot) ?? VillageState(seed: 71, streets: streets)
        state.setPace(.generations)
        var completed = 0, samples = 0, altered = 0
        for _ in 0..<48 {
            state.advance(NeighbourShift.midpoint - state.elapsed % NeighbourShift.midpoint, streets: streets)
            guard let menu = VillageDecision(state),
                  let brief = ThoughtBrief(menu, state: state, previous: state.thoughts) else { continue }
            guard menu.decide({ VillageDecision.teaRank($0) }).0 != nil else {
                print("Tied local ranking, abstained at hour", state.date.hour)
                continue
            }
            let intent = LocalDeliberation.appointment(menu)
            let town = state
            let deadline = now + 8
            let task = Task.detached(priority: .utility) {
                await intent.evaluate(snapshot: town, streets: streets, deadline: deadline,
                                      judge: { VillageDecision.teaRank($0) }, resources: resources)
            }
            var active: LanguageReading?
            while now < deadline {
                try await Task.sleep(nanoseconds: 100_000_000)
                let current = engine.reading
                if current.phase == "thinking", current.output > 0 { active = current }
                if active != nil && current.phase != "thinking" { break }
            }
            guard let answer = await task.value else { fatalError("Missing planner answer") }
            let sample = engine.reading
            print("Hour", town.date.hour, "choices", brief.options.count, "CPU futures", answer.futures, sample)
            samples += 1
            precondition(sample.phase == "ready" && sample.output > 0 && active != nil)
            var owner = VillageAgent(town, streets: streets), reader = owner
            owner.start(0, streets: streets)
            reader.start(0, streets: streets)
            precondition(intent.apply(answer, to: &owner))
            state = owner.state
            guard let signal = owner.languageSignal else { print("Forecast retained its choice"); continue }
            reader.project(signal)
            reader.project(signal)
            precondition(state == reader.state && state.valid && state.thoughts.count == completed + 1)
            completed += 1
            if backup == nil { print("Committed", state.thoughts.last!) }
            if state.thoughts.last!.changed { altered += 1 }
            if backup == nil, let proof = environment["STILLWICK_LANGUAGE_PROOF"] {
                let data = try JSONEncoder().encode(Proof(village: state, sample: sample, active: active))
                try data.write(to: URL(fileURLWithPath: proof), options: .atomic)
            }
        }
        precondition(samples > 0 && completed > 0)
        print(samples, "inferences,", completed, "admitted plans,", altered, "changed vs matched CPU + GPU forecasts")
        engine.stop()
        precondition(engine.reading.phase == "paused")
    }
}
