struct AppointmentComparison: Codable, Equatable {
    var ranked = 0, differentFromDirect = 0, changedBySocialScore = 0
    var changedByValues = 0, changedByDevelopment = 0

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
        if state.social.adaptive {
            let comparisons = zip(choices, scores).map { choice, score in
                var without = score, fixed = score
                for action in MindChoice.opportunities(menu, choice, in: state) {
                    guard let mind = state.minds.mind(action.actor), state.homes.account(for: action.actor) != nil
                    else { continue }
                    let now = state.social.values(mind).preference(action)
                    without -= now
                    fixed += PersonalValues(mind.traits, mind.values).preference(action) - now
                }
                return (without, fixed)
            }
            let absent = try winner(comparisons.map { $0.0 })
            let baseline = try winner(comparisons.map { $0.1 })
            if chosen.label != absent.label || chosen.visit != absent.visit { changedByValues += 1 }
            if chosen.label != baseline.label || chosen.visit != baseline.visit { changedByDevelopment += 1 }
        }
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
