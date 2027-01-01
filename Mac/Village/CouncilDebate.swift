extension VillageCouncil {
    func ballot(_ motion: CouncilMotion, _ person: Villager, traits: MindTraits, in state: VillageState,
                at tick: Int) -> CouncilIssue? {
        let selfID = PlacePerson(person)
        if let amendment = motion.amendment, amendment.pending {
            return consent(motion, offer: amendment, sponsor: person, traits: traits, in: state, at: tick)
        }
        guard motion.sponsor != selfID else { return nil }
        if motion.kind == .nomination {
            guard selfID == motion.candidate else { return nil }
            let busy = traits.ambition + traits.sociability + 20 < traits.caution ||
                state.social.obligations(person.id) > 2
            return issue(person.id, slot: state.neighbourhood.revision, peer: motion.sponsor, topic: "\(motion.sponsor.name) nominated you. Stand for election?",
                         detail: "Eight watched days of responsibility. The seat is unpaid.",
                         choices: [.accept, .decline], priority: 109, preferred: busy ? .decline : .accept)
        }
        guard motion.candidate != selfID else { return nil }
        let reset = motion.condition == nil ? 0 : (motion.amendment?.decided ?? 0)
        let previous = events.last { $0.tick > reset && $0.id == motion.id && $0.actor == selfID && $0.choice != nil }
        if let previous, tick - previous.tick < NeighbourShift.duration { return nil }
        let votes = motion.supporters.count + motion.opponents.count
        let yes = motion.supporters.contains(selfID), no = motion.opponents.contains(selfID)
        let peer = motion.candidate ?? motion.sponsor
        let affinity = affinity(person, with: peer, in: state, at: tick)
        let pro, con: CouncilChoice
        let caseFor, caseAgainst: String
        var score: Int
        switch motion.kind {
        case .nomination: return nil
        case .election:
            pro = .elect
            con = .reject
            score = affinity + traits.sociability / 5 - traits.caution / 6 - 48
            caseFor = "The village needs another voice on the council."
            caseAgainst = "Leave this seat open for another candidate."
        case .challenge:
            pro = .recall
            con = .retain
            let confidence = seats.first { $0.person == peer }?.confidence ?? 50
            score = 99 - confidence - affinity - traits.loyalty / 6
            caseFor = "Confidence stands at \(confidence)/100. Reopen the seat."
            caseAgainst = "Give this representative until the end of the term."
        case .policy, .repeal:
            guard let policy = motion.policy else { return nil }
            let value = weight(policy, for: person, traits: traits, in: state)
            pro = .support
            con = .oppose
            let repeal = motion.kind == .repeal
            score = (affinity - 50) / 3 + (repeal ? 16 - value : value - 18)
            let terms = repeal ? term?.condition : motion.condition
            if let terms {
                let adjustment = (interest(terms, traits: traits, in: state) - 48) / 4
                score += repeal ? -adjustment : adjustment
            }
            let benefit = policy.effect + (terms.map { " " + $0.effect } ?? "")
            let risk = policy.cost + (terms.map { " " + $0.cost } ?? "")
            caseFor = repeal ? risk : benefit
            caseAgainst = repeal ? benefit : risk
        }
        // A resident can reverse one vote, only after a different resident
        // expressed the opposing view. Never count both votes.
        let reconsidering = yes || no
        let other = events.reversed().first {
            $0.id == motion.id && $0.actor != selfID && $0.kind == .argument &&
                $0.tick > (previous?.tick ?? reset) && (($0.choice == con && !no) || ($0.choice == pro && !yes))
        }
        if reconsidering && (other == nil || motion.reconsidered.contains(person.id)) { return nil }
        let listener = other?.actor ?? peer
        if let other {
            let relation = state.social.inference(person.id, about: listener.id, at: tick)
            let pull = mode.usesPersuasion ?
                influence(of: listener.id, on: person.id, policy: motion.policy, in: state) :
                (relation.reliability + traits.curiosity) / 20
            score += other.choice == pro ? pull : -pull
        }
        let reason = "\(caseFor)\n\(caseAgainst)"
        var detail = "\(motion.supporters.count) for, \(motion.opponents.count) against. For. \(caseFor) Against. \(caseAgainst)"
        if let other { detail += " \(other.actor.name) \(other.action)." }
        if reconsidering { detail += " You voted \(yes ? "for" : "against"). Wait to keep your vote." }
        if mode.usesExpertise, let policy = motion.policy {
            detail += credentials(listener, on: policy)
            let voters = motion.supporters + motion.opponents
            let distinct = independentClaims(voters, on: motion)
            detail += " Distinct cited public measures across \(voters.count) votes: \(distinct). Repeating a tally adds no evidence."
        }
        if let inquiry = inquiries?.active, inquiry.law == motion.id {
            detail += " Inquiry #\(inquiry.id). " + (inquiry.finding ?? "")
        }
        detail += " " + publicFacts
        if mode.usesPersuasion && motion.kind == .policy && !reconsidering {
            return negotiation(motion, resident: selfID, traits: traits, score: score, detail: detail,
                               reason: reason, in: state, at: tick)
        }
        let choices = yes ? [con] : no ? [pro] : [pro, con]
        let best = score >= 0 ? pro : con
        return issue(person.id, slot: state.neighbourhood.revision, peer: listener, topic: motion.title + "?", detail: detail, choices: choices,
                     priority: reconsidering ? 102 : votes < 3 ? 98 : 94,
                     preferred: choices.contains(best) ? best : .wait, policy: motion.policy, reason: reason)
    }
}

extension CouncilPolicy {
    var cost: String {
        switch self {
        case .emergency, .maintenance: return "A new site may have to wait longer."
        case .fairness: return "A willing household may be unable to help again."
        case .rotation: return "The street that needs help most could lose its turn."
        case .reserve: return "A refund leaves fewer common coins for wages."
        case .winter: return "Other work may wait and fewer families can pledge."
        case .thrift: return "Larger reserves leave fewer homes able to contribute."
        case .teaching: return "Other worn sites could close before the library does."
        case .festival: return "A celebration could displace an urgent repair."
        }
    }
}
