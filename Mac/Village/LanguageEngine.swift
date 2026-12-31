import Foundation

/// One session, no background timer. A policy veto invalidates work at
/// once, even during model load. No process I/O holds the snapshot lock.
final class LanguageEngine: @unchecked Sendable {
    struct Answer: Sendable {
        let choice: Int
        let aim: MindAim
        let model: String
    }
    private struct Request: Encodable {
        let id: Int
        let context: String
        let options: [String]
        let tokens: Int
    }

    let model: LanguageModel
    private let queue = DispatchQueue(label: "Stillwick.MLX", qos: .utility)
    private var pipe: LanguagePipe? // queue only
    private let lock = NSLock()
    private var generation = 0
    private var retryAfter = 0.0
    private var status: LanguageReading
    var reading: LanguageReading { lock.withLock { status } }
    private var now: Double { ProcessInfo.processInfo.systemUptime }

    init(_ model: LanguageModel) {
        self.model = model
        status = LanguageReading(model: model.name, phase: "paused")
    }

    func stop() {
        lock.withLock {
            guard status.phase != "paused" else { return }
            generation += 1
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
        guard !Task.isCancelled,
              let epoch = lock.withLock({ status.phase == "ready" ? generation : nil }) else { return nil }
        return await withCheckedContinuation { continuation in
            queue.async {
                let answer = self.run(brief, revision: revision, deadline: deadline, epoch: epoch)
                continuation.resume(returning: answer)
            }
        }
    }

    private func run(_ brief: ThoughtBrief, revision: Int, deadline: Double, epoch: Int) -> Answer? {
        guard current(epoch), let pipe, deadline - now >= 2 else { return nil }
        do {
            let request = Request(id: revision, context: brief.context, options: brief.options,
                                  tokens: model.size == 14 ? 30 : 48)
            try pipe.send(JSONEncoder().encode(request))
            while true {
                let row = try pipe.next(id: revision, deadline: deadline) { self.current(epoch) }
                let sample = row.reading(model: model.name)
                if row.phase == "thinking" {
                    try publish(sample, epoch)
                    continue
                }
                guard row.phase == "ready", row.input > 0, row.output > 0, row.output <= request.tokens,
                      let choice = row.choice, brief.options.indices.contains(choice), let aim = row.aim
                else { throw LanguagePipe.Failure.invalid }
                try publish(sample, epoch)
                return Answer(choice: choice, aim: aim, model: model.name)
            }
        } catch {
            failed(epoch)
            return nil
        }
    }
}
