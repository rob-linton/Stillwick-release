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
    let inference: InferenceSample?
}

struct AppointmentComparison: Codable, Equatable {
    var ranked = 0, differentFromDirect = 0, changedBySocialScore = 0

    /// Match the elementary preference and the personal adjustment on the
    /// same menu. Use no wall-clock-limited rollout in this offline study.
    mutating func rank(_ state: inout VillageState, streets: District) throws {
        guard let menu = VillageDecision(state) else { return }
        let (label, visit) = menu.decide(VillageDecision.teaRank)
        guard let label else { return }
        let choices = menu.alternatives(visit: visit)
        let scores = choices.map { $0.preference + MindChoice.adjustment(menu, $0, in: state) }
        func winner(_ values: [Double]) throws -> ForecastChoice {
            guard let best = values.max(), values.allSatisfy(\.isFinite) else {
                throw StudyFailure("No finite appointment scores.")
            }
            // Ignore subtraction noise when checking an otherwise exact tie.
            let winners = choices.indices.filter { best - values[$0] <= 1e-10 }
            return winners.count == 1 ? choices[winners[0]] : ForecastChoice(label: label, visit: visit, preference: 0)
        }
        let chosen = try winner(scores)
        // Compare the same resident, history and menu. Remove only the
        // current ledger's additive term, never rewind its earlier effects.
        let withoutSocial = try winner(zip(choices, scores).map { choice, score in
            MindChoice.opportunities(menu, choice, in: state).reduce(score) { value, action in
                guard state.minds.mind(action.actor) != nil, state.homes.account(for: action.actor) != nil
                else { return value }
                return value - state.social.adjustment(action, in: state)
            }
        })
        if chosen.label != withoutSocial.label || chosen.visit != withoutSocial.visit { changedBySocialScore += 1 }
        var owner = VillageAgent(state, streets: streets)
        owner.start(0, streets: streets)
        guard menu.apply(to: &owner, label: chosen.label, visit: chosen.visit) else {
            throw StudyFailure("An appointment became invalid at tick \(state.elapsed).")
        }
        state = owner.state
        ranked += 1
        if chosen.label != label || chosen.visit != visit { differentFromDirect += 1 }
    }
}

@MainActor struct Replay {
    static let streets = District([.market, .east])
    let design: StudyDesign
    let responses: StudyResponses

    func run(_ initial: VillageState, policy: Policy, reload: Bool = false) async throws -> (ArmResult, VillageState) {
        var state = initial
        var network = NetworkMeasures(), previous = Set<ResidentPair>()
        var activity = SettlementTrace(), society = SocietyMeasures(), ranks = AppointmentComparison()
        var kinds = [String: Int](), lines = 0, count = 0
        let half = NeighbourShift.midpoint
        responses.resetCounters()
        for slot in 1...(design.days * 48) {
            // Sample one watched minute into each slot. Measurement of a
            // decision can never double-count events at the prior settlement.
            state.advance(30, streets: Self.streets)
            let date = state.date
            if policy != .rules {
                if date.minute == 31 && [0, 5, 6, 9, 11, 14, 17, 18].contains(date.hour) {
                    try ranks.rank(&state, streets: Self.streets)
                } else if count < (design.limit ?? Int.max) {
                    let work = CognitionOpportunity.candidates(in: state, initiative: policy == .society)
                    let job = work.first { design.size == nil || $0.kind.isConversation }
                    if let job {
                        let result = try await responses.choose(job, in: state)
                        let accepted = policy == .society ? state.applyReflection(result) :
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
            state.advance(half - 30, streets: Self.streets)
            try society.observe(state)
            activity.observe(state)
            guard state.valid, state.elapsed == slot * half else {
                throw StudyFailure("Invalid \(policy.rawValue) state for seed \(state.seed) at tick \(state.elapsed).")
            }
            if slot.isMultiple(of: 48) {
                if design.size != nil { await Task.yield() }
                previous = network.record(state.lineage, after: previous)
                if reload {
                    let data = try JSONEncoder().encode(state)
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
        guard policy == .society || state.social == SocialLedger() else {
            throw StudyFailure("Unexpected society data in a control.")
        }
        activity.counts.finish()
        try society.finish(state)
        return (ArmResult(policy: policy, familyDay: state.lineage.day, appointments: ranks, reflections: kinds,
                          publicLines: lines, network: network, encounters: activity.counts,
                          economy: EconomicMeasures(state.homes), society: society, inference: responses.sample), state)
    }
}
