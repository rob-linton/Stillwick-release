import Foundation
import Darwin

/// One village owner shares the planner and the optional Metal outlook
/// across displays. Neither needs its own clock or a per-view worker.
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
    private let meter: IntentionMeter?
    private var resources: StrategicPlanning?
    private var nextPolicyCheck = -Double.infinity
    private var progress: ForecastProgress?
    private var task: Task<Void, Never>?
    private var lastAttempt: Int?
    private var submitted: TimeInterval?
    private var result: (LocalDeliberation, VillageForecast.Result, TimeInterval, TimeInterval)?
    private var accepted = AIPerformance()
    private var workload = AIWorkload()
    var performance: AIPerformance {
        accepted.snapshot(busyMicroseconds: workload.microseconds(at: ProcessInfo.processInfo.systemUptime),
                          searching: progress != nil, liveFutures: progress?.completed ?? 0,
                          language: resources?.language?.reading)
    }

    /// Only the owner's confirmed, metered full-screen renewal calls this.
    /// The journal and desktop can inspect performance without starting work.
    func saverReading(_ state: VillageState) -> AIReading {
        var value = performance.reading
        if let meter {
            if permitted() { value.gpu = meter.sample(state) }
            else { meter.stop() }
        }
        return value
    }
    private var expiry: TimeInterval { planning ? (resources?.language == nil ? 7 : 9.5) : 1.25 }
    var working: Bool { task != nil }

    init(planning: Bool = false, meter: IntentionMeter? = nil, resources: StrategicPlanning? = nil,
         permitted: @escaping @MainActor () -> Bool = { Conditions.current.admitted },
         judge: @escaping Judge = { TeaWorker.rank($0) }) {
        self.planning = planning
        self.resources = planning ? resources : nil
        self.meter = planning ? meter : nil
        self.permitted = permitted
        self.judge = judge
    }

    nonisolated static func rank(_ inputs: [TeaFeatures]) -> Int? {
        VillageDecision.teaRank(inputs)
    }

    func configure(_ mode: LanguageMode) {
        stop()
        resources = StrategicPlanning(language: LanguageModel.installed(mode).map(LanguageEngine.init))
    }

    /// Preload once during a watched day. This uses the existing owner
    /// cadence even with every overlay hidden. No overnight warm process.
    private func maintainLanguage(_ agent: VillageAgent, now: Double) {
        guard let engine = resources?.language, now >= nextPolicyCheck else { return }
        nextPolicyCheck = now + 0.45
        if agent.clock.living, (5...18).contains(agent.state.date.hour), permitted() {
            engine.prepare()
        } else {
            engine.stop()
        }
    }

    func stop() {
        nextPolicyCheck = -Double.infinity
        resources?.language?.stop()
        meter?.stop()
        progress = nil
        task?.cancel()
        submitted = nil
        result = nil
    }

    /// The next existing village sample performs the validated commit.
    /// Reserve only the first half of the interval for a fresh decision,
    /// leaving several renewals to share it with a running projection.
    func sample(_ agent: inout VillageAgent, now: TimeInterval) -> Bool {
        maintainLanguage(agent, now: now)
        let date = agent.state.date
        guard agent.clock.living, (planning && date.hour == 0) || date.hour == 5 || date.hour == 6 || date.hour == 18 || date.hour == HelpRequest.hour ||
              StoryPlan.hours.contains(date.hour + 1),
              (30..<50).contains(date.minute) else {
            if submitted != nil || result != nil { stop() }
            return false
        }
        if let (intent, decision, start, seconds) = result {
            result = nil
            guard (0...expiry).contains(now-start), permitted(),
                  intent.apply(decision, to: &agent) else { return false }
            accepted.record(seconds: seconds, futures: decision.futures)
            return true
        }
        if let start = submitted, now - start > (planning ? expiry - 0.5 : 1) || !permitted() { stop() }
        let slot = agent.state.neighbourhood.revision
        guard date.minute < 45, lastAttempt != slot, task == nil else { return false }
        lastAttempt = slot
        guard permitted(), let intent = LocalDeliberation(agent.state, planning: planning) else { return false }
        // Only this owner can search. All displays get the same accepted
        // label. A new decision may spend only the remaining rolling budget.
        let remaining = VillageForecast.minuteAllowance - Double(workload.microseconds(at: ProcessInfo.processInfo.systemUptime)) / 1_000_000
        // Leave at least a renewal between the end of a late search and
        // the closing minute. Reserve the entire next interval up front.
        let window = Double(49 - date.minute) / 2 - 0.5
        let ready = resources?.language?.reading.phase == "ready"
        let maximum = ready && date.hour != 0 ? 8.0 : VillageForecast.budget
        let allowance = min(remaining, window, maximum)
        guard allowance > 0 else { return false }
        let snapshot = planning ? agent.state : nil
        let streets = agent.streets
        submitted = now
        let counter = planning ? ForecastProgress() : nil
        progress = counter
        task = Task.detached(priority: .utility) { [weak self, judge, resources] in
            let start = ProcessInfo.processInfo.systemUptime
            let decision = await intent.evaluate(snapshot: snapshot, streets: streets,
                                                 deadline: start + allowance, judge: judge, progress: counter, resources: resources)
            let end = ProcessInfo.processInfo.systemUptime
            await self?.receive(intent, decision, seconds: end-start, finished: end)
        }
        return false
    }

    private func receive(_ intent: LocalDeliberation, _ decision: VillageForecast.Result?,
                         seconds: TimeInterval, finished: TimeInterval) {
        workload.record(seconds: seconds, finished: finished)
        let start = submitted
        let active = task?.isCancelled == false
        progress = nil
        task = nil
        submitted = nil
        let limit = planning ? AIPerformance.limit : 0.1
        guard let start, active, (0...limit).contains(seconds), let decision, permitted() else { return }
        result = (intent, decision, start, seconds)
    }
}
