import Foundation

/// Measure a continuous, fully admitted minute. Only the disposable seed
/// can produce a journal proof. A missing reply is an observation, never
/// an instruction to manufacture a conversation or an appointment.
@main @MainActor enum SocietyTrial {
    static let streets = District([.market, .east])
    static var now: Double { ProcessInfo.processInfo.systemUptime }
    struct Proof: Encodable {
        let village: VillageState
        let sample: LanguageReading
        let activeVillage: VillageState?
        let active: LanguageReading?
        let gpuPackets: [String]
    }

    static func main() async throws {
        let env = ProcessInfo.processInfo.environment
        let script = URL(fileURLWithPath: env["STILLWICK_SCRIPT"] ?? "Mac/Language/infer.py")
        let mode: LanguageMode = env["STILLWICK_TEST_LLM"] == "8" ? .compact : .full
        guard PowerPolicy.permitsMotion, let model = LanguageModel.installed(mode, script: script)
        else { fatalError("Check AC power, motion policy and local model installation.") }
        var seed = VillageState(seed: 71, streets: streets)
        seed.setPace(.generations)
        let half = NeighbourShift.midpoint
        let night = env["STILLWICK_SOCIAL_NIGHT"] == "1"
        let target: CognitionKind = night ? .consolidation : .initiative
        let hours = night ? [21] : [7, 12, 15]
        for _ in 0..<144 {
            seed.advance(half, streets: streets)
            if hours.contains(seed.date.hour), seed.date.minute == 0,
               CognitionOpportunity.candidates(in: seed).first?.kind == target { break }
        }
        precondition(CognitionOpportunity.candidates(in: seed).first?.kind == target)
        let engine = LanguageEngine(model)
        let worker = TeaWorker(planning: true, meter: IntentionMeter(), resources: StrategicPlanning(language: engine),
                               permitted: { PowerPolicy.permitsMotion && ProcessInfo.processInfo.thermalState == .nominal })
        defer { worker.stop() }
        let load = now
        engine.prepare()
        while engine.reading.phase == "loading" && now - load < 32 { try await Task.sleep(nanoseconds: 50_000_000) }
        precondition(engine.reading.phase == "ready")
        print(model.name, "load seconds", now-load, "start hour", seed.date.hour)
        var owner = VillageAgent(seed, streets: streets)
        let start = now
        owner.start(start, streets: streets)
        var runs = 0, observations = 0, last: AIReading?
        var packets = [String](), snapshot: VillageState?, active: LanguageReading?, proof: Proof?
        while now - start < 60 {
            let instant = now
            owner.update(instant)
            let accepted = worker.sample(&owner, now: instant)
            let reading = worker.saverReading(owner.state)
            let sample = reading.language!, telemetry = reading.cognition!
            if let packet = reading.performanceToken, packet != packets.last { packets.append(packet) }
            if sample.phase == "thinking" {
                observations += 1
                if sample.output > 0 { active = sample; snapshot = owner.state }
            }
            if runs < telemetry.runs {
                runs = telemetry.runs
                print("Result", runs, Int(now-start), "s", telemetry.subject, sample.output, "tokens",
                      sample.milliseconds, "ms", Double(sample.tenthsPerSecond)/10, "tok/s", sample.memoryMB, "MiB peak")
            }
            if accepted, let record = owner.state.reflections.last, record.tick == owner.state.elapsed {
                precondition(owner.state.valid && record.model == model.name)
                print(record.kind.rawValue, record.stance.rawValue, record.line ?? "(no published line)")
                if let wrapped = SceneReflection(record) {
                    precondition(SceneReflection.read(wrapped.token[...]) == record)
                } else { preconditionFailure("Invalid receipt") }
                if proof == nil || record.kind.isConversation {
                    proof = Proof(village: owner.state, sample: sample, activeVillage: snapshot, active: active, gpuPackets: packets)
                }
            }
            last = reading
            try await Task.sleep(nanoseconds: 425_000_000)
        }
        worker.stop()
        var town = owner.state
        print("60s", runs, "runs", observations, "live samples", last!.cognition!.activePercent, "% in requests",
              town.social.commitments.map { $0.status.rawValue }, "public lines", town.reflections.compactMap(\.line).count)
        precondition(town.valid && observations > 0 && runs >= 2 && proof != nil)
        if night {
            precondition(town.social.commitments.isEmpty && town.reflections.allSatisfy {
                ($0.kind == .consolidation || $0.kind == .tomorrow) && $0.line == nil
            })
        }
        if let path = env["STILLWICK_SOCIAL_PROOF"] {
            try JSONEncoder().encode(proof!).write(to: URL(fileURLWithPath: path), options: .withoutOverwriting)
        }
        // Use the real schedule to resolve these exact commitments.
        for _ in 0..<192 {
            town.advance(half - town.elapsed % half, streets: streets)
            precondition(town.valid)
            if !town.social.commitments.contains(where: { $0.status.open }) { break }
        }
        print("Outcomes", town.social.commitments.map { $0.status.rawValue })
        let bytes = try JSONEncoder().encode(town)
        let reopened = try JSONDecoder().decode(VillageState.self, from: bytes)
        precondition(reopened == town && reopened.valid)
    }
}
