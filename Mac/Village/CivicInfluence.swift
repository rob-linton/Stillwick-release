extension CouncilPolicy {
    /// A public good and a competing consideration for each proposal.
    var values: (PoliticalValue, PoliticalValue) {
        switch self {
        case .maintenance: return (.stewardship, .innovation)
        case .emergency: return (.responsibility, .fairness)
        case .rotation: return (.fairness, .prosperity)
        case .fairness: return (.fairness, .independence)
        case .reserve: return (.community, .independence)
        case .thrift: return (.independence, .community)
        case .winter: return (.security, .prosperity)
        case .festival: return (.tradition, .security)
        case .teaching: return (.innovation, .tradition)
        }
    }
}

extension VillageCouncil {
    func opinion(of id: Int, policy: CouncilPolicy) -> Int {
        guard let profile = outlook?.profile(id) else { return 0 }
        return min(16, max(-16, (profile.score(policy.values.0) - profile.score(policy.values.1)) / 4))
    }

    /// Source credibility belongs to this listener on this question. A
    /// sponsor's role, independent corroboration and track record all matter.
    func influence(of speaker: Int, on listener: Int, policy: CouncilPolicy?, in state: VillageState) -> Int {
        let tie = state.social.inference(listener, about: speaker, at: state.neighbourhood.revision * NeighbourShift.midpoint)
        let track = reviews.filter { $0.term.policy == policy && $0.term.sponsor.id == speaker }
            .suffix(3).reduce(0) { $0 + ($1.success ? 2 : -2) }
        let view = policy.map { abs(opinion(of: listener, policy: $0)) / 3 } ?? 0
        let side = motion?.supporters.contains { $0.id == speaker } ?? false
        let others = side ? motion?.supporters : motion?.opponents
        let peers = others?.filter { $0.id != speaker && $0.id != listener } ?? []
        var agreement = peers.count
        var expertise = 0
        if mode.usesExpertise, let motion, let policy {
            let cited = independentClaims(peers + (others?.filter { $0.id == speaker } ?? []), on: motion)
            let first = independentClaims(others?.filter { $0.id == speaker } ?? [], on: motion)
            agreement = max(0, cited - first)
            expertise = ((inquiries?.skill(speaker, for: policy) ?? 50) - 50) / 5
        }
        let interest = motion?.sponsor.id == speaker ? 2 : 0
        let evidence = events.last { $0.id == motion?.id && $0.actor.id == speaker }?.argument == nil ? 0 : 2
        let weight = (tie.reliability + tie.affinity) / 14 + track + agreement + expertise
        return max(0, min(18, weight + evidence - interest - view))
    }
}
