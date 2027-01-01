/// A ranking is a resident's local fallback. It also decides which
/// proposals reach their shortlist. Inference may disagree with it.
extension VillageCouncil {
    func affinity(_ person: Villager, with peer: PlacePerson, in state: VillageState, at tick: Int) -> Int {
        let tie = state.social.inference(person.id, about: peer.id, at: tick)
        // Overlapping votes form loose, issue-dependent alliances. Family
        // membership confers no vote and nobody inherits an old position.
        let history = reviews.reduce(0) { total, item in
            func side(_ id: Int) -> Int {
                if item.term.supporters.contains(where: { $0.id == id }) { return 1 }
                return item.term.opponents.contains(where: { $0.id == id }) ? -1 : 0
            }
            return total + side(person.id) * side(peer.id)
        }
        return (tie.affinity + tie.reliability) / 2 + 3 * history + 2 * state.collective.reputation(peer.id)
    }

    func weight(_ rule: CouncilPolicy, for person: Villager, traits: MindTraits, in state: VillageState) -> Int {
        let closures = recent(\.closedHalfHours) + today.closedHalfHours
        let shortage = recent(\.shortages) + today.shortages
        let site = state.places.sites
        let score: Int
        switch rule {
        case .maintenance:
            score = traits.caution / 4 + min(18, 5 * site.filter { $0.wear >= 2 }.count)
        case .emergency:
            score = traits.generosity / 5 + min(20, closures / 5)
        case .rotation:
            let lanes = state.neighbourhood.district.visible
            let empty = lanes.filter { street in
                guard let index = Visit.allCases.firstIndex(of: street) else { return false }
                return !history.suffix(3).contains { $0.ordersByStreet[index] > 0 }
            }
            score = traits.loyalty / 4 + (lanes.count > 1 ? min(16, empty.count * 8) : -12)
        case .fairness:
            score = traits.generosity / 4 + min(18, recent(\.repeatPayers) * 6 + today.wealthGap / 4)
        case .reserve:
            score = traits.ambition / 4 + min(20, recent(\.failures) * 4 + closures / 6)
        case .thrift:
            score = traits.caution / 4 + min(14, shortage * 3)
        case .winter:
            let winter = state.season == .autumn || state.season == .winter
            score = traits.caution / 5 + (winter ? 12 : -6) + (person.trade == .fisher || person.trade == .baker ? 12 : 0)
        case .festival:
            score = traits.sociability / 4 + (person.trade == .musician ? 24 : 2)
        case .teaching:
            let pupils = state.lineage.people.contains { !$0.stage(on: state.lineage.day).grown }
            score = traits.curiosity / 4 + (person.trade == .teacher ? 18 : 0) + (pupils ? 6 : -5)
        }
        let learning = reviews.last { $0.term.policy == rule }.map { $0.success ? 5 : -12 } ?? 0
        // A second consecutive trial displaces other concerns. Curiosity
        // and the number of ignored alternatives temper the private score.
        let run = reviews.reversed().prefix { $0.term.policy == rule }.count
        let values = mode.usesBeliefs ? opinion(of: person.id, policy: rule) : 0
        let prior = research?.weight(rule, for: person.id) ?? 0
        var recommendation = 0
        if let ledger = inquiries, let file = ledger.active, file.policy == rule,
           let lead = file.investigator, file.phase == .listed || file.phase == .voting {
            // A well-documented case earns an agenda slot more readily
            // than a vote. Quotations of the same source add nothing.
            let expertise = (ledger.skill(lead.id, for: rule) - 50) / 10
            recommendation = (file.phase == .listed ? 6 : 2) * file.sources + expertise
        }
        return score + learning + values + prior + recommendation - min(2, run) * (traits.curiosity / 6 + 5)
    }

    func candidate(for person: Villager, in state: VillageState, at tick: Int) -> PlacePerson? {
        let day = state.lineage.day
        var best: (Int, PlacePerson)?
        for other in state.lineage.people {
            guard person.id != other.id, SocialLedger.mobile(other, day: day),
                  !seats.contains(where: { $0.person.id == other.id }), predecessor?.id != other.id,
                  !events.suffix(20).contains(where: { $0.choice == .decline && $0.actor.id == other.id }) else { continue }
            let peer = PlacePerson(other)
            let rotation = (7 * other.id + 3 * person.id + today.day) % 17
            let score = affinity(person, with: peer, in: state, at: tick) + rotation
            if score > best?.0 ?? Int.min { best = (score, peer) }
        }
        return best?.1
    }

    var publicFacts: String {
        let samples = recent(\.samples) + today.samples
        let closed = recent(\.closedHalfHours) + today.closedHalfHours
        let failed = recent(\.failures) + today.failures
        let repeaters = recent(\.repeatPayers) + today.repeatPayers
        var text = "Over \(samples) half-hours, \(closed) closed site half-hours, \(failed) failed projects and \(repeaters) repeat payments."
        if let last = reviews.last {
            text += " \(last.term.policy.title) \(last.success ? "met" : "missed") the goal. \(last.outcome)"
        }
        return text
    }
}
