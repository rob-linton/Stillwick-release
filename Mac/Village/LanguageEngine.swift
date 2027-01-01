import Foundation

/// One session, no background timer. A policy veto invalidates work at
/// once, even during model load. No process I/O holds the snapshot lock.
final class LanguageEngine: @unchecked Sendable {
    struct Answer: Sendable {
        let choice: Int
        let aim: MindAim
        let model: String
        var line: String? = nil
        var argument: PolicyArgument? = nil
        var policyEvidence: PolicyEvidence? = nil
    }
    private struct Request: Encodable {
        let id: Int
        let context: String
        let options: [String]
        let tokens: Int
        let reflection: Bool
        let budgetMillis: Int
        let dialogue: DialogueCue?
        let forecast: AgreementForecast?
        let civic: CivicForecast?
        let policy: [PolicyPath]?
        let debates: [Int]?
        let review: Bool
    }

    let model: LanguageModel
    private let queue = DispatchQueue(label: "Stillwick.MLX", qos: .utility)
    private var pipe: LanguagePipe? // queue only
    private let lock = NSLock()
    private var generation = 0
    private var retryAfter = 0.0
    private var status: LanguageReading
    private var occupied = false
    private var usage = InferenceTelemetry()
    var reading: LanguageReading { lock.withLock { status } }
    private var now: Double { ProcessInfo.processInfo.systemUptime }

    func measurement(day: Int, reason: String, pending: Int) -> (LanguageReading, CognitionTelemetry) {
        lock.withLock {
            let label: String
            switch status.phase {
            case "thinking": label = "Thinking"
            case "loading": label = "Loading model"
            case "unavailable": label = "Model unavailable"
            default: label = reason
            }
            return (status, usage.snapshot(at: now, day: day, status: label, pending: pending))
        }
    }

    init(_ model: LanguageModel) {
        self.model = model
        status = LanguageReading(model: model.name, phase: "paused")
    }

    func stop() {
        lock.withLock {
            guard status.phase != "paused" else { return }
            generation += 1
            occupied = false
            usage.end(at: now)
            status = LanguageReading(model: model.name, phase: "paused")
            queue.async { self.pipe = nil }
        }
    }

    func prepare() {
        lock.withLock {
            guard ["paused", "unavailable"].contains(status.phase), now >= retryAfter else { return }
            status = LanguageReading(model: model.name, phase: "loading")
            let epoch = generation
            queue.async { self.load(epoch) }
        }
    }

    private func current(_ epoch: Int) -> Bool { lock.withLock { epoch == generation } }
    private func publish(_ value: LanguageReading, _ epoch: Int) throws {
        guard value.packet != nil else { throw LanguagePipe.Failure.invalid }
        try lock.withLock {
            guard epoch == generation else { throw LanguagePipe.Failure.interrupted }
            status = value
        }
    }

    private func failed(_ epoch: Int) {
        pipe = nil
        lock.withLock {
            guard epoch == generation else { return }
            usage.end(at: now)
            retryAfter = now + 60
            status = LanguageReading(model: model.name, phase: "unavailable")
        }
    }

    private func load(_ epoch: Int) {
        guard current(epoch) else { return }
        do {
            let session = try LanguagePipe(model)
            let ready = try session.next(id: 0, deadline: now + 30) { self.current(epoch) }
            guard ready.phase == "ready" else { throw LanguagePipe.Failure.invalid }
            pipe = session
            try publish(ready.reading(model: model.name), epoch)
        } catch { failed(epoch) }
    }

    func infer(_ brief: ThoughtBrief, revision: Int, deadline: Double) async -> Answer? {
        await submit(context: brief.context, options: brief.options, subject: brief.subject,
                     revision: revision, deadline: deadline, reflection: false)
    }

    func reflect(_ event: CognitionOpportunity, subject: String, revision: Int, deadline: Double,
                 snapshot: VillageState? = nil) async -> Answer? {
        await submit(context: event.context, options: event.options, subject: subject,
                     revision: revision, deadline: deadline, reflection: true, dialogue: event.dialogue,
                     forecast: event.forecast, civic: event.civicForecast, turn: event.turn,
                     study: event.policyStudy, snapshot: event.policyStudy == nil ? nil : snapshot, task: event.work)
    }

    private func submit(context: String, options: [String], subject: String, revision: Int,
                        deadline: Double, reflection: Bool, dialogue: DialogueCue? = nil,
                        forecast: AgreementForecast? = nil, civic: CivicForecast? = nil, turn: Int = 0,
                        study: PolicyStudy? = nil, snapshot: VillageState? = nil,
                        task: CognitionTask = .resident) async -> Answer? {
        guard !Task.isCancelled, (0...1_111_111_111).contains(revision),
              (2...9).contains(options.count), Set(options).count == options.count,
              let epoch = lock.withLock({ () -> Int? in
                  guard !occupied, status.phase == "ready" else { return nil }
                  occupied = true
                  return generation
              }) else { return nil }
        let date = VillageDate(ticks: revision * NeighbourShift.midpoint)
        return await withCheckedContinuation { continuation in
            queue.async {
                defer { self.lock.withLock { if self.generation == epoch { self.occupied = false } } }
                let needsStudy = study?.options.isEmpty == false
                guard self.lock.withLock({
                    guard self.generation == epoch else { return false }
                    self.usage.begin(at: self.now, subject: subject)
                    self.usage.task = needsStudy ? .forecast : task
                    if let study, study.research {
                        self.usage.research = ResearchProgress(phase: needsStudy ? "Comparing paths" : "Resident",
                                                              days: needsStudy ? 30 : 0, records: study.records)
                    }
                    return true
                }) else { continuation.resume(returning: nil); return }
                var paths: [PolicyPath]?
                if needsStudy, let study {
                    guard let snapshot, snapshot.neighbourhood.revision == revision,
                          let rows = study.paths(in: snapshot, permitted: {
                              self.current(epoch) && deadline - self.now >= 3
                          }) else {
                        self.lock.withLock { if self.generation == epoch { self.usage.end(at: self.now) } }
                        continuation.resume(returning: nil)
                        return
                    }
                    paths = rows
                }
                let seconds = max(0, min(CognitionBudget.maximumWindow, deadline - self.now))
                let tokens = CognitionBudget.tokens(size: self.model.size, seconds: seconds,
                                                    reflective: reflection, night: NightReflection.isNight(date),
                                                    previousRate: self.reading.tenthsPerSecond)
                let request = Request(id: reflection ? 2_000_000_000 * (1 + turn) + revision : revision,
                                      context: context, options: options, tokens: tokens,
                                      reflection: reflection, budgetMillis: Int(seconds * 1000),
                                      dialogue: dialogue, forecast: forecast, civic: civic, policy: paths,
                                      debates: study?.debates, review: study?.research == true)
                let answer = self.run(request, task: task, day: date.day, deadline: deadline, epoch: epoch)
                continuation.resume(returning: answer)
            }
        }
    }

    private func run(_ request: Request, task: CognitionTask, day: Int, deadline: Double, epoch: Int) -> Answer? {
        guard let pipe, deadline - now >= 2, current(epoch) else {
            lock.withLock { if generation == epoch { usage.end(at: now) } }
            return nil
        }
        do {
            try pipe.send(JSONEncoder().encode(request))
            while true {
                let row = try pipe.next(id: request.id, deadline: deadline) { self.current(epoch) }
                let sample = row.reading(model: model.name)
                if row.phase == "thinking" {
                    try lock.withLock {
                        guard generation == epoch else { throw LanguagePipe.Failure.interrupted }
                        usage.task = task
                        if let stage = row.stage {
                            guard request.review, let current = usage.research,
                                  ResearchProgress.stages.contains(stage) else { throw LanguagePipe.Failure.invalid }
                            usage.research = ResearchProgress(phase: stage, days: current.days, records: current.records)
                        }
                    }
                    try publish(sample, epoch)
                    continue
                }
                guard row.phase == "ready", row.input > 0, row.output > 0, row.output <= request.tokens,
                      let choice = row.choice, request.options.indices.contains(choice), let aim = row.aim
                else { throw LanguagePipe.Failure.invalid }
                guard sample.packet != nil else { throw LanguagePipe.Failure.invalid }
                guard (request.debates?.contains(choice) == true) == (row.argument != nil) else {
                    throw LanguagePipe.Failure.invalid
                }
                var evidence: PolicyEvidence?
                if let paths = request.policy {
                    guard let stress = row.stress, let proof = PolicyEvidence(paths: paths, totals: stress)
                    else { throw LanguagePipe.Failure.invalid }
                    evidence = proof
                } else if row.stress != nil { throw LanguagePipe.Failure.invalid }
                try lock.withLock {
                    guard generation == epoch else { throw LanguagePipe.Failure.interrupted }
                    usage.end(at: now, completedOn: day)
                    if let evidence { usage.comparisons = evidence.comparisons }
                    status = sample
                }
                return Answer(choice: choice, aim: aim, model: model.name,
                              line: request.dialogue == nil ? nil : row.line, argument: row.argument, policyEvidence: evidence)
            }
        } catch {
            failed(epoch)
            return nil
        }
    }
}
