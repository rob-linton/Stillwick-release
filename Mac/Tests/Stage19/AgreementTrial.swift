import Foundation

/// Every model receives the same five independent snapshots. Intervening
/// fixture decisions create the cases and are never counted as model turns.
@main @MainActor enum AgreementTrial {
    static let district = District([.market, .east, .west])
    static var now: Double { ProcessInfo.processInfo.systemUptime }

    static func pause(_ reason: String) -> Never {
        FileHandle.standardError.write(Data((reason + "\n").utf8))
        exit(2)
    }

    static func main() async throws {
        let env = ProcessInfo.processInfo.environment
        let script = URL(fileURLWithPath: env["STILLWICK_SCRIPT"] ?? "Mac/Language/infer.py")
        let mode: LanguageMode = env["STILLWICK_TEST_LLM"] == "8" ? .compact : .full
        guard let model = LanguageModel.installed(mode, script: script), allowed else {
            pause("Requires installed weights, AC, nominal thermal state and processing headroom")
        }
        let engine = LanguageEngine(model)
        defer { engine.stop() }
        let start = now
        var spent = AIWorkload(), capacity = PlanningHeadroom()
        engine.prepare()
        while engine.reading.phase == "loading", now - start < 31 {
            guard allowed else { engine.stop(); pause("Power, thermal or load veto") }
            try await Task.sleep(nanoseconds: 50_000_000)
        }
        precondition(engine.reading.phase == "ready")
        print(model.name, "load", Int((now - start) * 1000), "ms")
        var duration = 0, tokens = 0, lines = 0, samples = 0
        var state = VillageState(seed: 71, streets: district)
        state.useStage19Policy()
        state.setPace(.generations)
        var cases = [CognitionStance.reschedule, .agree, .delegate, .requestFee, .payFee]
        let half = NeighbourShift.midpoint
        for slot in 0..<144 where !cases.isEmpty {
            for _ in 0..<CognitionRecord.maximumPerSlot {
                guard let job = CognitionOpportunity.candidates(in: state).first else { break }
                var choice = job.options.firstIndex(of: CognitionStance.offer.phrase) ?? 0
                if job.kind == .negotiation {
                    let issue = state.social.negotiation(for: job.actor, in: state)!
                    if state.elapsed == 3600 { choice = issue.choices.firstIndex(of: .relocate) ?? 0 }
                    if let target = cases.first, let index = issue.choices.firstIndex(of: target) {
                        choice = index
                        cases.removeFirst()
                        precondition(job.forecast != nil && issue.id == job.agreement)
                        guard allowed else { engine.stop(); pause("Power, thermal or load veto") }
                        // Preserve the real load taper. Wait for a complete
                        // trial window without advancing the fixture clock.
                        while true {
                            let time = now, seconds = CognitionBudget.maximumWindow
                            guard allowed else { engine.stop(); pause("Power, thermal or load veto") }
                            capacity.sample(at: time, load: TeaWorker.Conditions.current.load)
                            if capacity.room(upTo: seconds, at: time, occupied: spent.overlap) == seconds { break }
                            try await Task.sleep(nanoseconds: 250_000_000)
                        }
                        let began = now
                        let run = Task { await engine.reflect(job, subject: "Agreement trial", revision: slot,
                                                              deadline: began + CognitionBudget.maximumWindow) }
                        // Check policy during inference, including on a slow first request.
                        while engine.reading.phase != "thinking" && now - began < 1.5 {
                            try await Task.sleep(nanoseconds: 10_000_000)
                        }
                        while engine.reading.phase == "thinking" {
                            if !allowed { engine.stop(); run.cancel(); break }
                            try await Task.sleep(nanoseconds: 250_000_000)
                        }
                        guard let answer = await run.value, allowed,
                              let row = job.makeRecord(in: state, choice: answer.choice, aim: answer.aim,
                                                       model: answer.model, line: answer.line) else {
                            pause("No usable reply. Check power, load and time budget")
                        }
                        var copy = state, viewer = state
                        let wire = SceneReflection(row)!
                        precondition(copy.applyReflection(row) && copy.valid)
                        viewer.advance(120, streets: district)
                        copy.advance(120, streets: district)
                        precondition(viewer.applyReflection(SceneReflection.read(wire.token[...])!) && viewer == copy)
                        let end = now
                        spent.record(seconds: end - began, finished: end)
                        let value = engine.reading
                        duration += value.milliseconds
                        tokens += value.output
                        lines += row.line == nil ? 0 : 1
                        samples += 1
                        print(state.elapsed, issue.choices.map(\.rawValue), "→", row.stance.rawValue,
                              value.input, "in", value.output, "out", value.milliseconds, "ms",
                              Double(value.tenthsPerSecond) / 10, "tok/s", value.memoryMB, "MiB",
                              row.line ?? "(silent)")
                        if cases.isEmpty { break }
                    }
                }
                let row = job.makeRecord(in: state, choice: choice, aim: .support, model: model.name)!
                precondition(state.applyReflection(row) && state.valid)
                state.advance(CognitionRecord.spacing, streets: district)
            }
            state.advance((slot + 1) * half - state.elapsed, streets: district)
        }
        precondition(cases.isEmpty && samples == 5)
        print("Five validated decisions", duration, "ms", tokens, "tokens", lines, "public lines")
    }

    static var allowed: Bool {
        let policy = TeaWorker.Conditions.current
        return policy.allowed && policy.nominal && (0..<0.85).contains(policy.load)
    }
}
