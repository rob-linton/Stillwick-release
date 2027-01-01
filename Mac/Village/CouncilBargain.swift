/// The same closed menu feeds local fallback and optional model choices.
/// A counteroffer pauses the vote for a living sponsor's decision.
extension VillageCouncil {
    func consent(_ item: CouncilMotion, offer: CouncilAmendment, sponsor: Villager, traits: MindTraits,
                 in state: VillageState, at tick: Int) -> CouncilIssue? {
        guard mode.usesAmendments, item.sponsor.id == sponsor.id, tick < offer.deadline else { return nil }
        let terms = offer.condition
        let relationship = affinity(sponsor, with: offer.mover, in: state, at: tick)
        let benefit = interest(terms, traits: traits, in: state)
        let accept = benefit + (relationship - 50) / 2 + offer.opponents.count * 8 >= 47
        let detail = "\(terms.effect) \(terms.cost) Consent discards all prior votes except your sponsorship. Refusal keeps the original vote. " + publicFacts
        return issue(sponsor.id, slot: state.neighbourhood.revision, peer: offer.mover,
                     topic: "\(offer.mover.name) asked to change “\(item.title)” to include “\(terms.title)”. Agree?",
                     detail: detail, choices: [.acceptTerms, .refuseTerms], priority: 112,
                     preferred: accept ? .acceptTerms : .refuseTerms, policy: item.policy)
    }

    func interest(_ condition: CouncilCondition, traits: MindTraits, in state: VillageState) -> Int {
        switch condition {
        case .emergency:
            return traits.generosity + min(25, (recent(\.closedHalfHours) + today.closedHalfHours) / 3)
        case .meals:
            return traits.caution + min(24, 6 * (recent(\.shortages) + today.shortages))
        case .winter:
            return traits.loyalty + (state.season == .winter || state.season == .autumn ? 12 : -18)
        case .earlyReview:
            return traits.curiosity + min(24, recent(\.failures) * 8)
        }
    }

    func negotiation(_ item: CouncilMotion, resident: PlacePerson, traits: MindTraits, score: Int,
                     detail: String, reason: String, in state: VillageState, at tick: Int) -> CouncilIssue? {
        guard let policy = item.policy, !item.abstainers.contains(resident) else { return nil }
        let votes = item.supporters.count + item.opponents.count
        let inquiry = item.questions.first { $0.asker == resident && $0.followUp == nil }
        if let inquiry, inquiry.answered == nil { return nil }
        // Reserve the last vote for an outstanding question. There is no
        // automatic vote if its author never returns before closing time.
        let returning = inquiry != nil
        let score = score + (inquiry?.change ?? 0)
        if votes >= 4 && !returning && item.questions.contains(where: { $0.followUp == nil && state.lineage.person($0.asker.id) != nil }) { return nil }

        var menu: [CouncilChoice] = [.support, .oppose]
        var preference: CouncilChoice = score >= 0 ? .support : .oppose
        var priority = returning ? 110 : votes < 3 ? 98 : 94
        var context = detail
        if let inquiry, let reply = inquiry.reply {
            let credit = inquiry.witness.map { " From " + $0.name + ". " } ?? " "
            context += " You asked to \(inquiry.kind.title.lowercased())." + credit + reply + " Vote now or abstain."
        }
        let early = tick + 6 * NeighbourShift.duration < item.opened + SocialLedger.day
        let clear = !item.questions.contains { $0.followUp == nil }
        if early && clear && !returning {
            if mode.usesAmendments && item.amendment == nil {
                let options = CouncilCondition.allCases.filter { $0.permits(policy) }
                let preferred = options.max { interest($0, traits: traits, in: state) < interest($1, traits: traits, in: state) }
                let condition: CouncilCondition = policy == .rotation ? .emergency : (preferred ?? .earlyReview)
                menu.append(condition.choice)
                context += " Change offered. \(condition.effect) \(condition.cost) The sponsor must agree before a fresh vote."
                if votes >= 2 && abs(score) <= 24 && interest(condition, traits: traits, in: state) >= 57 {
                    preference = condition.choice
                    priority = 103
                }
            }
            if item.questions.count < 2 && !item.questions.contains(where: { $0.asker == resident }) && votes < 4 {
                let seekCost = traits.caution >= traits.curiosity || policy == .thrift || policy == .fairness
                let check: CouncilChoice = seekCost ? .askCost : .askEvidence
                menu.append(check)
                let seekOthers = votes < 3 && item.opponents.isEmpty && traits.sociability >= 50
                if votes < 3 { menu.append(.askDissent) }
                if preference.condition == nil && abs(score) <= 10 && traits.caution + traits.curiosity >= 105 {
                    preference = seekOthers ? .askDissent : check
                    priority = 101
                }
            }
        }
        menu.append(.abstain)
        if preference.question == nil && preference.condition == nil && abs(score) <= 2 && traits.caution > 52 {
            preference = .abstain
        }
        return issue(resident.id, slot: state.neighbourhood.revision, peer: item.sponsor,
                     topic: item.title + "?", detail: context, choices: menu, priority: priority,
                     preferred: preference, policy: policy, reason: reason)
    }
}
