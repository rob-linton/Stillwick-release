import Foundation
import Darwin

/// One village owner schedules bounded CPU work across all displays.
/// No timer, polling loop, model file, GPU work, network or per-view worker.
@MainActor
final class TeaWorker {
    struct Conditions {
        let allowed: Bool
        let nominal: Bool
        let idle: TimeInterval
        let load: Double
        var admitted: Bool { admits(activeSaver: false) }

        func admits(activeSaver: Bool) -> Bool {
            let wait: TimeInterval = activeSaver ? 2 : 120
            return allowed && nominal && idle.isFinite && idle >= wait && load >= 0 && load < 0.85
        }

        @MainActor static var current: Self {
            let system = ProcessInfo.processInfo
            var load = 0.0
            let known = getloadavg(&load, 1) == 1
            return Self(allowed: PowerPolicy.permitsMotion, nominal: system.thermalState == .nominal,
                        idle: InputAge.seconds, load: known ? load / Double(max(1, system.activeProcessorCount)) : 1)
        }
    }

    typealias Judge = @Sendable ([TeaFeatures]) -> Int?
    private let permitted: @MainActor () -> Bool
    private let judge: Judge
    private let planning: Bool
    private var task: Task<Void, Never>?
    private var lastAttempt: Int?
    private var submitted: TimeInterval?
    private var result: (VillageDecision, VillageForecast.Result, TimeInterval, TimeInterval)?
    private var accepted = AIPerformance()
    private var workload = AIWorkload()
    var performance: AIPerformance {
        accepted.snapshot(busyMicroseconds: workload.microseconds(at: ProcessInfo.processInfo.systemUptime))
    }
    var working: Bool { task != nil }

    init(planning: Bool = false, permitted: @escaping @MainActor () -> Bool = { Conditions.current.admitted },
         judge: @escaping Judge = { TeaWorker.rank($0) }) {
        self.planning = planning
        self.permitted = permitted
        self.judge = judge
    }

    nonisolated static func rank(_ inputs: [TeaFeatures]) -> Int? {
        VillageDecision.teaRank(inputs)
    }

    func stop() {
        task?.cancel()
        submitted = nil
        result = nil
    }

    /// The next existing village sample performs the validated commit.
    /// Reserve only the first half of the interval for a fresh decision,
    /// leaving several renewals to share it with a running projection.
    func sample(_ agent: inout VillageAgent, now: TimeInterval) -> Bool {
        let date = agent.state.date
        guard agent.clock.living, date.hour == 5 || date.hour == 6 || date.hour == 18 || date.hour == HelpRequest.hour ||
              StoryPlan.hours.contains(date.hour + 1),
              (30..<50).contains(date.minute) else {
            if submitted != nil || result != nil { stop() }
            return false
        }
        if let (intent, decision, start, seconds) = result {
            result = nil
            guard (0...1.25).contains(now-start), permitted(),
                  intent.apply(to: &agent, label: decision.label, visit: decision.visit) else { return false }
            accepted.record(seconds: seconds, futures: decision.futures)
            return true
        }
        if let start = submitted, now - start > 1 || !permitted() { stop() }
        let slot = agent.state.neighbourhood.revision
        guard date.minute < 45, lastAttempt != slot, task == nil else { return false }
        lastAttempt = slot
        guard permitted(), let intent = VillageDecision(agent.state) else { return false }
        // Only this owner can search. All displays get the same accepted
        // label. A new decision may spend only the remaining rolling budget.
        let remaining = 2.0 - Double(workload.microseconds(at: ProcessInfo.processInfo.systemUptime)) / 1_000_000
        guard remaining > 0 else { return false }
        let snapshot = planning ? agent.state : nil
        let streets = agent.streets
        submitted = now
        task = Task.detached(priority: .utility) { [weak self, judge] in
            let start = ProcessInfo.processInfo.systemUptime
            let (label, visit) = intent.decide(judge)
            var decision: VillageForecast.Result?
            if let label {
                let original = VillageForecast.Result(label: label, visit: visit, futures: 0)
                if let snapshot {
                    let deadline = start + min(remaining, VillageForecast.budget)
                    decision = await VillageForecast.search(intent, in: snapshot, streets: streets,
                                                            original: original, deadline: deadline)
                } else {
                    decision = original
                }
            }
            let end = ProcessInfo.processInfo.systemUptime
            await self?.receive(intent, decision, seconds: end-start, finished: end)
        }
        return false
    }

    private func receive(_ intent: VillageDecision, _ decision: VillageForecast.Result?,
                         seconds: TimeInterval, finished: TimeInterval) {
        workload.record(seconds: seconds, finished: finished)
        let start = submitted
        let active = task?.isCancelled == false
        task = nil
        submitted = nil
        let limit = planning ? AIPerformance.limit : 0.1
        guard let start, active, (0...limit).contains(seconds), let decision, permitted() else { return }
        result = (intent, decision, start, seconds)
    }
}
