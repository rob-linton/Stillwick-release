/// For an appointment with a single decision maker. Use the same identity
/// filter as the legal menu and never reveal another resident's private view.
enum ReflectionReminder {
    static func line(for mind: ResidentMind, names: [Int: String], in state: VillageState) -> String? {
        guard let mark = state.reflections.last(where: {
            $0.actor == mind.person && ($0.partner.map { names[$0] != nil } ?? true)
        }), state.elapsed - mark.tick < CognitionRecord.horizon else { return nil }
        let aim = mark.aim.title.lowercased()
        if let evidence = mark.evidence {
            guard mind.memories.contains(where: {
                CognitionEvidence($0) == evidence && (mark.partner == nil || $0.other == mark.partner)
            }) else { return "Your recent priority was to \(aim)." }
        }
        let other = mark.partner.flatMap { names[$0] }.map { " concerning \($0)" } ?? ""
        let memory = mark.kind == .consolidation ? mark.evidence.map { " (\($0.kind.title))" } ?? "" : ""
        return "Your recent preference\(other) was to \(mark.stance.phrase)\(memory), then \(aim). Reconsider if needed."
    }
}
