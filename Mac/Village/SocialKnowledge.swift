extension SocialLedger {
    mutating func learn(from row: CognitionRecord, other: Int, in state: VillageState) {
        guard row.stance != .distance, row.stance != .decline,
              let mind = state.minds.mind(row.actor) else { return }
        // A report concerns somebody other than speaker and listener.
        // No private beliefs, money or family matters can travel.
        func fresh(_ subject: Int, _ origin: Int) -> Bool {
            subject != other && subject != row.actor && state.lineage.person(subject) != nil &&
                row.tick > origin && row.tick - origin < 3 * Self.day &&
                !knowledge.contains { $0.actor == other && $0.subject == subject && $0.origin == origin }
        }
        let fact: SocialFact
        if let mark = mind.memories.last(where: {
            guard let person = $0.other else { return false }
            return [.gave, .received, .company, .lesson, .rivalry].contains($0.kind) && fresh(person, $0.tick)
        }), let subject = mark.other {
            let action: MindExperience = mark.kind == .gave ? .received : mark.kind == .received ? .gave : mark.kind
            fact = SocialFact(actor: other, source: row.actor, subject: subject, witness: row.actor,
                tick: row.tick, origin: mark.tick, confidence: min(85, mark.confidence), kind: action)
        } else if let previous = knowledge.last(where: {
            $0.actor == row.actor && $0.witness != other && $0.source != other &&
                $0.confidence >= 40 && fresh($0.subject, $0.origin)
        }) {
            fact = SocialFact(actor: other, source: row.actor, subject: previous.subject, witness: previous.witness,
                tick: row.tick, origin: previous.origin, confidence: previous.confidence * 2 / 3, kind: previous.kind)
        } else { return }
        if knowledge.count == 64 { knowledge.removeFirst() }
        knowledge.append(fact)
    }
}
