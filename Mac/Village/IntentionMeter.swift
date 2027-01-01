import Foundation

/// One background lane in the companion. A confirmed renewal can collect
/// the previous measurement and dispatch one new batch. No queued work,
/// no display callback, and no access to the village writer from Metal.
@MainActor
final class IntentionMeter {
    typealias Estimate = @Sendable (VillageState, Int) -> GPUIntentEstimate?
    typealias Prepare = @Sendable () -> Estimate?

    // Keep one stable reference across the detached task and actor hop.
    // Returning and recaching the bare function added a pair of Swift
    // calling-convention adapters per batch, eventually exhausting the stack.
    private final class Kernel: Sendable {
        let estimate: Estimate
        init(_ estimate: @escaping Estimate) { self.estimate = estimate }
    }

    private let clock: () -> TimeInterval
    private let prepare: Prepare
    private var kernel: Kernel?
    private var failed = false
    private var job: Task<Void, Never>?
    private var revision: Int?
    private var next = 0
    private var trials = 0, completed = 0
    private var latest: AIGPUReading?
    private var measuredAt = -Double.infinity
    private var submittedAt = -Double.infinity
    private var workload = AIWorkload()
    var working: Bool { job != nil }

    convenience init(prepare: @escaping Prepare = {
        guard let gpu = GPUIntentions() else { return nil }
        return { town, batch in gpu.estimate(town, batch: batch) }
    }) {
        self.init(clock: { ProcessInfo.processInfo.systemUptime }, prepare: prepare)
    }

    init(clock: @escaping () -> TimeInterval, prepare: @escaping Prepare) {
        self.clock = clock
        self.prepare = prepare
    }

    func stop() {
        job?.cancel()
        kernel = nil
        latest = nil
        revision = nil
        // Retain the minute's charge and the job handle until it drains.
    }

    func sample(_ town: VillageState) -> AIGPUReading? {
        let now = clock()
        let slot = town.neighbourhood.revision
        if revision != slot {
            revision = slot
            next = 0
            trials = 0
            completed = 0
        }
        // A measurement covers the previous pulse. Never hold an old
        // value on screen indefinitely if a device stops answering.
        let visible = now - measuredAt < 1.25 ? latest : nil
        guard !failed, job == nil, next < 30, now - submittedAt >= 0.4,
              workload.microseconds(at: now) < 500_000 else { return visible }
        let batch = next
        next += 1
        submittedAt = now
        job = Task.detached(priority: .utility) { [weak self, prepare, kernel] in
            let run = kernel ?? prepare().map(Kernel.init)
            let result = Task.isCancelled ? nil : run?.estimate(town, batch)
            await self?.receive(run, result, slot: slot, batch: batch)
        }
        return visible
    }

    private func receive(_ run: Kernel?, _ result: GPUIntentEstimate?, slot: Int, batch: Int) {
        let now = clock()
        let cancelled = job?.isCancelled != false
        job = nil
        if let result, result.microseconds > 0 {
            workload.record(seconds: Double(result.microseconds) / 1_000_000, finished: now)
        }
        guard !cancelled else { return }
        guard let run else { failed = true; return }
        kernel = run
        guard revision == slot else { return }
        guard let result, (1...1_000_000).contains(result.microseconds),
              (1...1_000_000).contains(result.samples), (0...result.samples).contains(result.successes)
        else {
            // No open intentions, unavailable counters or command failure.
            // Wait for the next half hour before trying this snapshot again.
            next = 30
            latest = nil
            return
        }
        trials += result.samples
        completed += result.successes
        measuredAt = now
        latest = AIGPUReading(microseconds: result.microseconds,
                              goalPercent: (100 * completed + trials / 2) / trials,
                              batch: batch + 1, revision: slot)
    }
}
