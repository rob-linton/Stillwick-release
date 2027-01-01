import Foundation

/// Isolated, accelerated village. A real worker answers successive policy
/// questions. No forced agreement, editing the choice or selecting winners.
@main @MainActor enum PolicyTrial {
    static var now: Double { ProcessInfo.processInfo.systemUptime }
    static let streets = District([.market, .east])
    static let half = NeighbourShift.midpoint

    static func requirePower() throws {
        let conditions = TeaWorker.Conditions.current
        guard conditions.allowed, conditions.nominal, (0..<0.85).contains(conditions.load)
        else { throw TrialError.powerOrLoad }
    }

    enum TrialError: Error { case missingAssets, powerOrLoad, expired, missingOpportunities }

    static func main() async {
        do { try await run() } catch {
            FileHandle.standardError.write(Data("Stopped the disposable trial (\(error)). Check power, load and the local worker.\n".utf8))
            exit(2)
        }
    }

    static func run() async throws {
        let env = ProcessInfo.processInfo.environment
        let script = URL(fileURLWithPath: env["STILLWICK_SCRIPT"] ?? "Mac/Language/infer.py")
        let mode: LanguageMode = env["STILLWICK_TEST_LLM"] == "8" ? .compact : .full
        guard let model = LanguageModel.installed(mode, script: script) else { throw TrialError.missingAssets }
        try requirePower()
        let engine = LanguageEngine(model)
        defer { engine.stop() }
        let began = now
        engine.prepare()
        while engine.reading.phase == "loading" && now - began < 31 {
            try requirePower()
            try await Task.sleep(nanoseconds: 50_000_000)
        }
        guard engine.reading.phase == "ready" else { throw TrialError.expired }
        print(model.name, "loaded in", Int((now - began) * 1000), "ms")
        var capacity = PlanningHeadroom(), spent = AIWorkload(), state = VillageState(seed: 71, streets: streets)
        #if STILLWICK_REVIEW
        precondition(state.council.mode == .research)
        #elseif STILLWICK_COMPROMISE
        state.useStage22Policy()
        #else
        state.useStage21Policy()
        #endif
        state.setPace(.generations)
        var runs = 0, inputs = 0, outputs = 0, milliseconds = 0, rows = 0, cases = 0, deferred = 0
        let mature = env["STILLWICK_MATURE_COUNCIL"] == "1"
        let first = mature ? 12 * 48 : 0
        if mature {
            // Same seed after twelve watched days of ordinary resident rules.
            state.advance(first * half, streets: streets)
            precondition(state.valid)
            print("After twelve dates", state.places.sites.count, "sites and", state.council.reviews.count, "reviews")
        }
        for slot in first..<(first + 48 * 40) {
            state.advance(slot * half + 10 - state.elapsed, streets: streets)
            guard let job = CognitionOpportunity.candidates(in: state).first(where: {
                $0.policyStudy?.options.isEmpty == false &&
                (env["STILLWICK_INQUIRIES"] != "1" || $0.policyStudy?.investigating == true)
            }), let study = job.policyStudy, let id = job.agreement else { continue }
            let window = CognitionBudget.maximumWindow
            while true {
                try requirePower()
                capacity.sample(at: now, load: TeaWorker.Conditions.current.load)
                if capacity.room(upTo: window, at: now, occupied: spent.overlap) == window { break }
                try await Task.sleep(nanoseconds: 250_000_000)
            }
            let start = now
            let sampleDay = state.date.day
            let monitor = Task { () -> [String] in
                var stages = [String]()
                while !Task.isCancelled {
                    do { try requirePower() } catch { engine.stop(); break }
                    if let progress = engine.measurement(day: sampleDay, reason: "", pending: 0).1.research,
                       stages.last != progress.phase { stages.append(progress.phase) }
                    try? await Task.sleep(nanoseconds: 50_000_000)
                }
                return stages
            }
            let reply = await engine.reflect(job, subject: "Motion #\(id)", revision: slot, deadline: start + window, snapshot: state)
            monitor.cancel()
            let stages = await monitor.value
            if !stages.isEmpty { print("Sampled", stages.joined(separator: " → ")) }
            try requirePower()
            guard let answer = reply, now <= start + window, answer.line == nil, let proof = answer.policyEvidence,
                  let record = job.makeRecord(in: state, choice: answer.choice, aim: answer.aim, model: answer.model,
                                              policyEvidence: proof, argument: answer.argument)
            else {
                let reading = engine.reading
                print("Stopped at", slot, reading.phase, reading.input, "in", reading.output, "out", reading.milliseconds, "ms")
                throw TrialError.expired
            }
            spent.record(seconds: now - start, finished: now)
            var screen = state
            precondition(state.applyReflection(record) && state.valid)
            let packet = SceneReflection(record)!
            screen.advance(120, streets: streets)
            state.advance(120, streets: streets)
            precondition(screen.applyReflection(SceneReflection.read(packet.token[...])!) && screen == state)
            let reading = engine.reading
            precondition(proof.rows.count == study.options.count && proof.valid)
            rows += proof.rows.count
            cases += proof.comparisons
            if record.stance == .councilWait { deferred += 1 }
            print("Compared", proof.comparisons, "matched cases in", proof.rows.first?.horizons?.count ?? 1,
                  "windows, owner+worker", Int(1000 * (now - start)), "ms, wire", packet.token.count)
            #if STILLWICK_REVIEW
            precondition(proof.rows.allSatisfy { $0.horizons?.count == 4 })
            #elseif STILLWICK_COMPROMISE
            precondition(proof.rows.allSatisfy { $0.horizons?.count == 3 })
            #endif
            print(proof.summary)
            runs += 1
            inputs += reading.input
            outputs += reading.output
            milliseconds += reading.milliseconds
            print(slot, "#\(id)", state.council.events.last!.summary, reading.input, "in", reading.output, "out",
                  reading.milliseconds, "ms", Double(reading.tenthsPerSecond) / 10, "tokens/s", reading.memoryMB, "MiB peak")
            fflush(stdout)
            if runs == 6 { break }
        }
        guard runs == 6 else { throw TrialError.missingOpportunities }
        if let path = env["STILLWICK_COUNCIL_PROOF"] {
            try JSONEncoder().encode(state).write(to: URL(fileURLWithPath: path), options: .atomic)
        }
        var follow = state
        for _ in 0..<((state.council.mode.usesResearch ? 30 : 6) * 48) {
            follow.advance(half, streets: streets)
            precondition(follow.valid)
        }
        for review in follow.council.reviews where review.tick > state.elapsed {
            if let comparison = review.term.projection { print(review.term.policy.title, comparison.summary) }
        }
        print(runs, "applied choices,", rows, "paths,", cases, "stress combinations,", deferred, "waits,", inputs, "input,", outputs, "output,", milliseconds, "ms")
    }
}
