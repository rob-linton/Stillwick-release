import Foundation
import Darwin

/// Run one small batch of CPU comparisons in a quiet part of the evening. No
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
    private let permitted: @MainActor () -> Bool
    private let judge: Judge
    private var task: Task<Void, Never>?
    private var lastAttempt: Int?
    private var submitted: TimeInterval?
    private var result: (TeaRequest, Int, Int?, TimeInterval)?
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
        guard agent.clock.living, date.hour == 18, (30..<50).contains(date.minute) else {
            if submitted != nil || result != nil { stop() }
            return false
        }
        if let (intent, label, visit, start) = result {
            result = nil
            guard (0...1.25).contains(now-start), permitted() else { return false }
            return agent.accept(intent, label: label, visit: visit)
        }
        if let start = submitted, now - start > 1 || !permitted() { stop() }
        guard date.minute < 45, lastAttempt != date.day, task == nil,
              let intent = TeaRequest(agent.state) else { return false }
        lastAttempt = date.day
        guard permitted() else { return false }
        submitted = now
        let inputs = intent.options
        task = Task.detached(priority: .utility) { [weak self, judge] in
            let start = ProcessInfo.processInfo.systemUptime
            let label = Task.isCancelled ? nil : judge(inputs)
            let visit = label == nil ? nil : TeaWorker.rank(intent.visits.map(\.input))
            let end = ProcessInfo.processInfo.systemUptime
            await self?.receive(intent, label: label, visit: visit, seconds: end-start)
        }
        return false
    }

    private func receive(_ intent: TeaRequest, label: Int?, visit: Int?, seconds: TimeInterval) {
        let start = submitted
        let active = task?.isCancelled == false
        task = nil
        submitted = nil
        guard let start, active, seconds <= 0.1, let label, permitted() else { return }
        result = (intent, label, visit, start)
    }
}
