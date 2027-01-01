/// The second side must recognise the same meeting from its own memory.
/// Only the outward proposal is shared, never the other person's beliefs,
/// reasons, household balances or intended follow-up.
enum SocialReasoning {
    // The register reports losses and the post closes failed plans at
    // midnight. Keep these through waking hours after a quiet night.
    static func window(for experience: MindExperience) -> Int {
        switch experience {
        case .loss, .setback: return ThoughtRecord.day
        default: return 8 * NeighbourShift.midpoint
        }
    }

    static func issues(for mind: ResidentMind, prior: [CognitionRecord], in state: VillageState, initiative: Bool = true) -> [CognitionIssue] {
        return mind.memories.reversed().compactMap { memory in
            guard state.elapsed - memory.tick < window(for: memory.kind) else { return nil }
            let evidence = CognitionEvidence(memory)
            guard !prior.contains(where: { $0.evidence == evidence &&
                ($0.partner == nil || $0.partner == memory.other) }) else { return nil }
            if memory.kind == .loss { return CognitionIssue(kind: .loss, priority: 98, evidence: evidence) }
            if memory.kind == .setback { return CognitionIssue(kind: .setback, priority: 82, evidence: evidence) }
            if memory.kind == .shortage, let home = state.homes.account(for: mind.person), home.need > 0 {
                return CognitionIssue(kind: .household, priority: 89, evidence: evidence)
            }
            guard evidence.social, let other = memory.other, let partner = state.lineage.person(other),
                  partner.stage(on: state.lineage.day) != .infant else { return nil }
            if let offer = state.reflections.last(where: {
                $0.kind == .exchange && $0.actor == other && $0.partner == mind.person &&
                    $0.evidence?.tick == memory.tick && $0.evidence?.kind == counterpart(of: memory.kind)
            }) {
                if initiative && offer.stance == .distance { return nil }
                return CognitionIssue(kind: .reply, priority: 110, partner: other,
                                      evidence: evidence, signal: offer.stance)
            }
            if initiative && state.social.adaptive {
                // An encounter can become a real invitation. Check the same
                // pair, recent refusals and each person's existing obligations
                // before composing any public speech. Replies above stay open.
                let ledger = state.social
                let now = state.neighbourhood.revision * NeighbourShift.midpoint
                guard ledger.obligations(mind.person) < 2, ledger.obligations(other) < 2,
                      ledger.hasRoom(in: state),
                      !ledger.commitments.contains(where: {
                          $0.involves(mind.person) && $0.involves(other) &&
                          ($0.status.open || ($0.status == .declined && now - $0.updated < SocialLedger.day))
                      }) else { return nil }
            }
            let significant = [.received, .gave, .rivalry, .fulfilled].contains(memory.kind)
            let score = (significant ? 75 : 50) + memory.strength / 5
            return CognitionIssue(kind: .exchange, priority: score, partner: other, evidence: evidence)
        }
    }

    private static func counterpart(of kind: MindExperience) -> MindExperience {
        switch kind {
        case .gave: return .received
        case .received: return .gave
        default: return kind
        }
    }
}
