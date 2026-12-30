import Foundation
import Darwin

/// Share one CPU worker across all decision windows. No
/// timer, polling loop, model file, GPU work, network or per-view worker.
@MainActor
final class TeaWorker {
    struct Conditions {
        let allowed: Bool
        let nominal: Bool
        let idle: TimeInterval
        let load: Double
        var admitted: Bool { allowed && nominal && idle.isFinite && idle >= 120 && load >= 0 && load < 0.85 }

        @MainActor static var current: Self {
            let system = ProcessInfo.processInfo
            var load = 0.0
            let known = getloadavg(&load, 1) == 1
            return Self(allowed: PowerPolicy.permitsMotion, nominal: system.thermalState == .nominal,
                        idle: InputAge.seconds, load: known ? load / Double(max(1, system.activeProcessorCount)) : 1)
        }
    }

    typealias Judge = @Sendable ([TeaFeatures]) -> Int?
    private enum Intent {
        case place(PlaceRequest)
        case morning(GoalRequest)
        case neighbours(StoryRequest)
        case lunch(HelpRequest)
        case tea(TeaRequest)

        init?(_ state: VillageState) {
            if let place = PlaceRequest(state) { self = .place(place) }
            else if let goal = GoalRequest(state) { self = .morning(goal) }
            else if let lunch = HelpRequest(state) { self = .lunch(lunch) }
            else if let story = StoryRequest(state) { self = .neighbours(story) }
            else if let tea = TeaRequest(state) { self = .tea(tea) }
            else { return nil }
        }

        func decide(_ judge: Judge) -> (Int?, Int?) {
            guard !Task.isCancelled else { return (nil, nil) }
            switch self {
            case let .place(request): return (PlaceFeatures.rank(request.options), nil)
            case let .morning(request): return (GoalFeatures.rank(request.options), nil)
            case let .neighbours(request): return (PersonalGoals.rank(request.goals), nil)
            case let .lunch(request):
                return (HelpFeatures.rank(request.plan.options.map(\.features)), nil)
            case let .tea(request):
                let label = judge(request.options)
                let visit = label == nil ? nil : TeaWorker.rank(request.visits.map(\.input))
                return (label, visit)
            }
        }

        func apply(to agent: inout VillageAgent, label: Int, visit: Int?) -> Bool {
            switch self {
            case let .place(request): return agent.accept(request, label: label)
            case let .morning(request): return agent.accept(request, label: label)
            case let .neighbours(request): return agent.accept(request, label: label)
            case let .lunch(request): return agent.accept(request, label: label)
            case let .tea(request): return agent.accept(request, label: label, visit: visit)
            }
        }
    }

    private let permitted: @MainActor () -> Bool
    private let judge: Judge
    private var task: Task<Void, Never>?
    private var lastAttempt: Int?
    private var submitted: TimeInterval?
    private var result: (Intent, Int, Int?, TimeInterval, TimeInterval)?
    private var accepted = AIPerformance()
    private var workload = AIWorkload()
    var performance: AIPerformance {
        accepted.snapshot(busyMicroseconds: workload.microseconds(at: ProcessInfo.processInfo.systemUptime))
    }
    var working: Bool { task != nil }

    init(permitted: @escaping @MainActor () -> Bool = { Conditions.current.admitted },
         judge: @escaping Judge = { TeaWorker.rank($0) }) {
        self.permitted = permitted
        self.judge = judge
    }

    nonisolated static func rank(_ inputs: [TeaFeatures]) -> Int? {
        guard inputs.count == Invitation.guests.count else { return nil }
        let scores = inputs.map(TeaRanker.score)
        guard !Task.isCancelled, let best = scores.max(), scores.allSatisfy(\.isFinite),
              scores.filter({ $0 == best }).count == 1 else { return nil }
        return scores.firstIndex(of: best)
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
        if let (intent, label, visit, start, seconds) = result {
            result = nil
            guard (0...1.25).contains(now-start), permitted(),
                  intent.apply(to: &agent, label: label, visit: visit) else { return false }
            accepted.record(seconds: seconds)
            return true
        }
        if let start = submitted, now - start > 1 || !permitted() { stop() }
        let slot = agent.state.neighbourhood.revision
        guard date.minute < 45, lastAttempt != slot, task == nil else { return false }
        lastAttempt = slot
        guard permitted(), let intent = Intent(agent.state) else { return false }
        submitted = now
        task = Task.detached(priority: .utility) { [weak self, judge] in
            let start = ProcessInfo.processInfo.systemUptime
            let (label, visit) = intent.decide(judge)
            let end = ProcessInfo.processInfo.systemUptime
            await self?.receive(intent, label: label, visit: visit, seconds: end-start, finished: end)
        }
        return false
    }

    private func receive(_ intent: Intent, label: Int?, visit: Int?, seconds: TimeInterval, finished: TimeInterval) {
        workload.record(seconds: seconds, finished: finished)
        let start = submitted
        let active = task?.isCancelled == false
        task = nil
        submitted = nil
        guard let start, active, (0...AIPerformance.limit).contains(seconds), let label, permitted() else { return }
        result = (intent, label, visit, start, seconds)
    }
}
