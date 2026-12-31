import Foundation

struct InferenceSample: Codable, Equatable {
    var requests = 0, draftTokens = 0, milliseconds = 0
}

/// The optional AC experiment bypasses the idle wait for a foreground test.
/// A power veto aborts the comparison. It must never switch to fake answers.
@MainActor final class StudyResponses {
    private let engine: LanguageEngine?
    private(set) var sample: InferenceSample?
    func resetCounters() { sample = nil }
    private var guardTask: Task<Void, Never>?
    private var interrupted = false
    private var headroom = PlanningHeadroom()
    private var workload = AIWorkload()
    private var now: Double { ProcessInfo.processInfo.systemUptime }

    init(_ design: StudyDesign) throws {
        guard let size = design.size else { engine = nil; return }
        let script = URL(fileURLWithPath: "Mac/Language/infer.py")
        guard let model = LanguageModel.installed(size == 8 ? .compact : .full, script: script)
        else { throw StudyFailure("Install the selected local model using Mac/Language/README.md.") }
        engine = LanguageEngine(model)
    }

    private func normalizedLoad() -> Double? {
        let system = ProcessInfo.processInfo
        var load = 0.0
        guard !interrupted, PowerPolicy.permitsMotion, system.thermalState == .nominal,
              getloadavg(&load, 1) == 1 else { return nil }
        let ratio = load / Double(max(1, system.activeProcessorCount))
        return PlanningHeadroom.seconds(load: ratio) > 0 ? ratio : nil
    }

    // Preserve the companion's rolling allowance across arms and seeds.
    // A short wait in wall time leaves the simulated instant unchanged.
    private func window(for tick: Int) async throws -> Double {
        while let load = normalizedLoad() {
            let instant = now
            headroom.sample(at: instant, load: load)
            let room = headroom.room(upTo: CognitionBudget.maximumWindow, at: instant,
                                     occupied: workload.overlap(endingAt:))
            if let seconds = CognitionBudget.reflectionWindow(tick: tick, remaining: room) { return seconds }
            try await Task.sleep(nanoseconds: 300_000_000)
        }
        throw StudyFailure("Local inference no longer has enough headroom.")
    }

    func prepare() async throws {
        guard let engine else { return }
        guard normalizedLoad() != nil else { throw StudyFailure("Check power, heat, motion settings and load.") }
        engine.prepare()
        guardTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 300_000_000)
                guard !Task.isCancelled, let self else { return }
                if self.normalizedLoad() == nil { self.interrupted = true; self.stop(); return }
            }
        }
        let start = now
        while engine.reading.phase == "loading", now - start < 32 {
            try await Task.sleep(nanoseconds: 50_000_000)
        }
        guard engine.reading.phase == "ready" else { throw StudyFailure("Local model did not load.") }
    }

    func stop() {
        guardTask?.cancel()
        engine?.stop()
    }

    func choose(_ job: CognitionOpportunity, in state: VillageState, turn: Int) async throws -> CognitionRecord {
        let revision = state.neighbourhood.revision
        let answer: LanguageEngine.Answer
        if let engine {
            let seconds = try await window(for: state.elapsed)
            let start = now
            guard let result = await engine.reflect(job, subject: job.kind.title,
                    revision: revision, deadline: start + seconds, snapshot: state), normalizedLoad() != nil
            else { throw StudyFailure("Local inference was interrupted or rejected. No comparison issued.") }
            let end = now
            workload.record(seconds: end - start, finished: end)
            answer = result
            let row = engine.reading
            var counters = sample ?? InferenceSample()
            counters.requests += 1
            counters.draftTokens += row.output
            counters.milliseconds += row.milliseconds
            sample = counters
        } else {
            // Common indexed draws. An abstention cannot shift the next
            // answer in one arm, and this never touches the world's RNG.
            let time = UInt64(revision) &* 0x9e3779b97f4a7c15
            let offset = UInt64(turn) &* 0xd1b54a32d192ed03
            var draws = VillageRandom(seed: state.seed ^ time ^ offset)
            let choice = draws.choose(job.options.count)
            let aim = MindAim.allCases[draws.choose(MindAim.allCases.count)]
            // An internal model code is required for the normal receipt path.
            // These in-memory receipts are never exported or displayed.
            answer = LanguageEngine.Answer(choice: choice, aim: aim, model: LanguageReading.models[0])
        }
        guard let record = job.makeRecord(in: state, choice: answer.choice, aim: answer.aim,
                                         model: answer.model, line: answer.line, policyEvidence: answer.policyEvidence, argument: answer.argument)
        else { throw StudyFailure("A synthetic village rejected the selected option at revision \(revision).") }
        return record
    }
}
