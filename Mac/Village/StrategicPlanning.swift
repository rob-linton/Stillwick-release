import Foundation

/// Optional, owner-only resources. Never initialize Metal on the animation
/// thread. One appointment at a time shares the same compiled pipeline.
final class StrategicPlanning: @unchecked Sendable {
    let language: LanguageEngine?
    private let lock = NSLock()
    private lazy var strategy = MetalStrategy()

    init(language: LanguageEngine?) { self.language = language }

    func assess(_ plan: VillageForecast) -> MetalAssessment? {
        guard !Task.isCancelled else { return nil }
        return lock.withLock { strategy }?.assess(plan)
    }
}

extension VillageForecast {
    /// Compare against the exact same completed scenarios. A plan can tip
    /// a close call but cannot outweigh a large loss in simulated welfare.
    func resolve(_ passes: [[Double]], metal: MetalAssessment?, brief: ThoughtBrief?,
                 answer: LanguageEngine.Answer?) -> Result? {
        let offsets = metal?.adjustments ?? Array(repeating: 0.0, count: choices.count)
        guard let baseline = resolve(passes, adjustments: offsets) else { return nil }
        guard !passes.isEmpty, offsets.count == choices.count, let brief, let answer,
              brief.matches(state: initial), LanguageReading.models.contains(answer.model),
              brief.options.indices.contains(answer.choice) else { return baseline }
        let continuing = choices.indices.map { i -> Double in
            let label = choices[i].label
            let prior = brief.continuation(label: label, previous: initial.thoughts, state: initial)
            return offsets[i] + prior
        }
        guard let prior = resolve(passes, adjustments: continuing) else { return nil }
        let scores = choices.indices.map { continuing[$0] + (choices[$0].label == answer.choice ? 1.5 : 0) }
        guard var result = resolve(passes, adjustments: scores) else { return nil }
        // Carry forward only a plan whose primary action actually won.
        // The independent second evening visit still uses the simulation.
        if result.label == answer.choice {
            result.language = LanguageDecision(revision: initial.neighbourhood.revision,
                label: result.label, visit: result.visit, aim: answer.aim, model: answer.model,
                changed: result.label != prior.label)
        }
        return result
    }

    func deliberate(_ resources: StrategicPlanning?, until deadline: Double,
                    progress: ForecastProgress?) async -> Result? {
        let clock = ProcessInfo.processInfo
        let cpuDeadline = min(deadline, clock.systemUptime + Self.budget)
        let language = resources?.language
        let brief = language == nil ? nil : ThoughtBrief(menu, state: initial, previous: initial.thoughts)
        @Sendable func propose() async -> LanguageEngine.Answer? {
            guard let brief, let language else { return nil }
            return await language.infer(brief, revision: initial.neighbourhood.revision, deadline: deadline)
        }
        async let answer = propose()
        let assessment = resources?.assess(self)
        let passes = await ForecastBatch.collect(count: rounds, deadline: cpuDeadline,
                                                 progress: progress, pathsPerRound: choices.count) { index in
            round(index) { clock.systemUptime < cpuDeadline }
        }
        return await resolve(passes, metal: assessment, brief: brief, answer: answer)
    }
}
