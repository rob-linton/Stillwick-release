/// The original episode and measured affection stay intact. The resident
/// can change the importance attached to that episode when weighing a
/// later opportunity. Only the most recent judgement of each type counts.
enum MemoryConsolidation {
    static func adjustment(_ action: MindChoice.Opportunity, in state: VillageState) -> Double {
        guard !action.rivalry, !state.reflections.isEmpty else { return 0 }
        let actor = action.actor
        let other = action.other
        let fresh = state.reflections.reversed().prefix { state.elapsed - $0.tick < CognitionRecord.horizon }
        let own = fresh.filter { $0.actor == actor }
        var score = 0.0
        if let last = own.first, last.aim == action.aim { score += 0.3 }
        if let plan = own.first(where: { $0.partner == nil && $0.stance.preference != nil }),
           plan.stance.preference == action.aim { score += 0.7 }
        if let memory = own.first(where: { $0.kind == .consolidation }),
           let evidence = memory.evidence, let mind = state.minds.mind(actor),
           let trace = mind.memories.first(where: {
               CognitionEvidence($0) == evidence && ($0.other == memory.partner || $0.kind == .loss)
           }), aligns(action, trace) {
            let caution = trace.kind == .setback || trace.kind == .rivalry
            let weight = memory.stance == .retain ? 0.65 : -0.35
            score += caution ? -weight : weight
        }
        if let other {
            // A reply influences the jointly available option, without
            // inserting somebody else's private account in a prompt.
            let direct = own.first { $0.partner == other && ($0.kind == .exchange || $0.kind == .reply) }
            let answer = fresh.first { $0.actor == other && $0.partner == actor && $0.kind == .reply }
            if let direct {
                switch direct.stance {
                case .invite, .welcome: score += action.aim == .connect ? 0.9 : 0.35
                case .offer, .returnHelp: score += action.aim == .support ? 1.1 : 0.35
                case .distance, .decline: score -= 1.0
                default: break
                }
                if let answer, direct.kind == .exchange, answer.evidence?.tick == direct.evidence?.tick {
                    score += answer.stance == .decline ? -1.25 : 0.35
                }
            }
        }
        return min(1.75, max(-1.75, score))
    }

    private static func aligns(_ action: MindChoice.Opportunity, _ memory: MindMemory) -> Bool {
        if let site = memory.site { return site == action.site }
        if memory.kind == .shortage { return action.aim == .provide }
        if memory.kind == .loss { return action.aim == .connect }
        guard let other = memory.other else { return false }
        return action.other == other
    }
}

private extension CognitionStance {
    var preference: MindAim? {
        switch self {
        case .supply: return .provide
        case .company: return .connect
        case .learn: return .learn
        case .support: return .support
        case .create: return .create
        default: return nil
        }
    }
}
