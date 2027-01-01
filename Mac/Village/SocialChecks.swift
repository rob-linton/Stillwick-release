extension SocialLedger {
    func matches(_ record: CognitionRecord, in state: VillageState) -> Bool {
        guard let other = record.partner, let actor = state.lineage.person(record.actor),
              let partner = state.lineage.person(other), Self.mobile(actor, day: state.lineage.day),
              Self.mobile(partner, day: state.lineage.day) else { return false }
        if record.kind == .negotiation {
            return turns.last?.matches(record) == true
        }
        if record.kind == .initiative {
            guard actor.home != partner.home, record.stance != .offer || state.homes.canGive(from: actor.id, to: partner.id)
            else { return false }
            if record.stance == .distance { return true }
            return commitments.contains { $0.id == record.tick && $0.actor == record.actor && $0.partner == other &&
                $0.stance == record.stance && $0.evidence == nil && $0.status == .proposed }
        }
        return commitments.contains {
            $0.actor == other && $0.partner == record.actor && $0.evidence == nil && $0.updated == record.tick &&
                $0.status == (record.stance == .decline ? .declined : record.stance == .postpone ? .deferred : .accepted)
        }
    }

    func valid(in state: VillageState) -> Bool {
        guard commitments.count <= Self.limit, events.count <= 64, plans.count <= 72,
              relationships.count <= 144, knowledge.count <= 64, turns.count <= Self.turnLimit,
              validPromises(in: state), validNegotiations(in: state),
              learning.valid(in: state) else { return false }
        let ids = 0..<state.lineage.nextID
        let times = 0...state.elapsed
        guard Set(plans.map { [$0.actor, PlanHorizon.allCases.firstIndex(of: $0.horizon)!] }).count == plans.count,
              Set(relationships.map { [$0.actor, $0.partner] }).count == relationships.count,
              plans.allSatisfy({ item in
            ids.contains(item.actor) && item.target != item.actor && item.target.map(ids.contains) != false &&
                times.contains(item.tick) && times.contains(item.last) && item.last >= item.tick &&
                (0...100).contains(item.progress)
        }), relationships.allSatisfy({ item in
            ids.contains(item.actor) && ids.contains(item.partner) && item.actor != item.partner &&
                times.contains(item.tick) && (item.attraction == 0 || Self.eligible(item.actor, item.partner, in: state.lineage)) &&
                [item.affection, item.trust, item.reliability, item.respect,
                    item.gratitude, item.resentment, item.familiarity, item.loyalty, item.attraction,
                    item.compatibility].allSatisfy { (0...100).contains($0) }
        }) else { return false }
        guard zip(knowledge, knowledge.dropFirst()).allSatisfy({ $0.tick < $1.tick }),
              Set(knowledge.map { [$0.actor, $0.subject, $0.origin] }).count == knowledge.count
        else { return false }
        return knowledge.allSatisfy {
            ids.contains($0.actor) && ids.contains($0.source) && ids.contains($0.witness) && ids.contains($0.subject) &&
                $0.actor != $0.source && $0.subject != $0.actor && $0.subject != $0.source &&
                $0.witness != $0.actor && $0.witness != $0.subject && ($0.witness == $0.source || $0.confidence <= 56) &&
                times.contains($0.tick) && times.contains($0.origin) && $0.origin < $0.tick &&
                $0.origin.isMultiple(of: Self.half) && (1...85).contains($0.confidence) && $0.tick - $0.origin < 3 * Self.day &&
                [.gave, .received, .company, .lesson, .rivalry].contains($0.kind)
        }
    }
}
