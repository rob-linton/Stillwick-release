import Foundation

struct ArmResult: Codable, Equatable {
    let policy: Policy
    let familyDay: Int
    let appointments: AppointmentComparison
    let reflections: [String: Int]
    let publicLines: Int
    let network: NetworkMeasures
    let encounters: SettlementMeasures
    let economy: EconomicMeasures
    let society: SocietyMeasures
    let works: ProjectMeasures?
    let governance: GovernanceMeasures?
    let research: ResearchMeasures?
    let compromise: CompromiseMeasures?
    let adaptation: AdaptationMeasures
    let inference: InferenceSample?
}

@MainActor struct Replay {
    static let streets = District([.market, .east])
    let design: StudyDesign
    let responses: StudyResponses

    func run(_ initial: VillageState, policy: Policy, reload: Bool = false) async throws -> (ArmResult, VillageState) {
        var state = initial
        if policy.mode != .off { state.studyCouncil(policy.mode) }
        if policy == .projects { state.useStage20Policy() }
        if policy == .adaptive { state.useStage19Policy() }
        if !policy.learning { state.useStage18Policy() }
        var works = design.projects ? ProjectMeasures() : nil
        var government = design.governance ? GovernanceMeasures() : nil
        var research = design.review ? ResearchMeasures() : nil
        var talks = design.compromise ? CompromiseMeasures() : nil
        let empty = state.social
        let turns = policy.learning ? design.turnsPerSlot : 1
        var experiment = AdaptationTrace()
        var network = NetworkMeasures(), previous = Set<ResidentPair>()
        var activity = SettlementTrace(), society = SocietyMeasures(), ranks = AppointmentComparison()
        var kinds = [String: Int](), lines = 0, count = 0
        let half = NeighbourShift.midpoint
        responses.resetCounters()
        for slot in 1...(design.days * 48) {
            if (slot - 1).isMultiple(of: 48) {
                experiment.beginDay(state.lineage)
                if (slot - 1) / 48 < design.shortageDays {
                    state.studyShortage()
                    guard state.valid else { throw StudyFailure("Bad reserve intervention at tick \(state.elapsed).") }
                }
            }
            // Sample one watched minute into each slot. Measurement of a
            // decision can never double-count events at the prior settlement.
            state.advance(30, streets: Self.streets)
            let date = state.date
            if policy != .rules {
                if date.minute == 31 && [0, 5, 6, 9, 11, 14, 17, 18].contains(date.hour) {
                    try ranks.rank(&state, streets: Self.streets)
                } else if count < (design.limit ?? Int.max) {
                    for turn in 0..<turns {
                        if turn > 0 { state.advance(300, streets: Self.streets) }
                        let work = CognitionOpportunity.candidates(in: state, initiative: policy.initiative)
                        guard let job = work.first(where: { design.size == nil || $0.kind.isConversation || $0.kind.isPublicDecision }) else { break }
                        let result = try await responses.choose(job, in: state, turn: turn)
                        let accepted = policy.initiative ? state.applyReflection(result) :
                            state.applyBaselineReflection(result)
                        guard accepted, state.valid else {
                            throw StudyFailure("Invalid \(result.kind.rawValue) turn for \(policy.rawValue) " +
                                "seed \(state.seed) at tick \(state.elapsed).")
                        }
                        count += 1
                        kinds[result.kind.rawValue, default: 0] += 1
                        if result.line != nil { lines += 1 }
                        try society.observe(state)
                    }
                }
            }
            state.advance(slot * half - state.elapsed, streets: Self.streets)
            works?.observe(state)
            government?.observe(state)
            talks?.observe(state)
            research?.observe(state)
            experiment.observe(state)
            try society.observe(state)
            activity.observe(state)
            guard state.valid, state.elapsed == slot * half else {
                throw StudyFailure("Invalid \(policy.rawValue) state for seed \(state.seed) at tick \(state.elapsed).")
            }
            if slot.isMultiple(of: 48) {
                experiment.endDay()
                if design.size != nil { await Task.yield() }
                previous = network.record(state.lineage, after: previous)
                if reload || design.governance {
                    let data = try JSONEncoder().encode(state)
                    if var measurements = government {
                        measurements.peakSave = max(measurements.peakSave, data.count)
                        government = measurements
                    }
                    guard data.count <= VillageState.byteLimit else { throw StudyFailure("Oversized ledger.") }
                    if !reload { continue }
                    let copy = try JSONDecoder().decode(VillageState.self, from: data)
                    guard data.count <= VillageState.byteLimit && copy == state else {
                        throw StudyFailure("State changed on reload at tick \(state.elapsed).")
                    }
                    state = copy
                }
            }
        }
        if let limit = design.limit, policy != .rules && count != limit {
            throw StudyFailure("Only \(count) of \(limit) requested turns available. Increase days or reduce requests.")
        }
        guard policy.initiative || state.social == empty else {
            throw StudyFailure("Unexpected society data in a control.")
        }
        if !policy.learning && (state.social.adaptive || state.social.learning != LearningLedger() || !state.social.turns.isEmpty) {
            throw StudyFailure("Adaptation leaked into a control.")
        }
        guard state.council.mode == policy.mode, state.collective.enabled == policy.publicWork, works?.authorisationsWithoutInspection ?? 0 == 0 else {
            throw StudyFailure("Invalid project policy or unseen order.")
        }
        activity.counts.finish()
        experiment.finish(state)
        try society.finish(state)
        return (ArmResult(policy: policy, familyDay: state.lineage.day, appointments: ranks, reflections: kinds,
                          publicLines: lines, network: network, encounters: activity.counts,
                          economy: EconomicMeasures(state.homes), society: society,
                          works: works, governance: government, research: research, compromise: talks, adaptation: experiment.counts, inference: responses.sample), state)
    }
}
