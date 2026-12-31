/// A night spans midnight. Generations can advance the family calendar
/// considerably during that interval, but only watched events qualify.
enum NightReflection {
    static func isNight(_ date: VillageDate) -> Bool { date.hour >= 19 || date.hour < 5 }

    static func firstMemory(at tick: Int) -> Int {
        // The village opens at 06:00, thirteen hours before evening.
        let hour = NeighbourShift.duration
        let evening = tick - (tick + 11 * hour) % ThoughtRecord.day
        return evening - 14 * hour
    }

    static func next(for mind: ResidentMind, prior: [CognitionRecord], in state: VillageState) -> CognitionIssue? {
        let dawn = firstMemory(at: state.elapsed)
        let evening = dawn + 14 * NeighbourShift.duration
        guard !prior.contains(where: { $0.tick >= evening }) else { return nil }
        let memories = mind.memories.filter { memory in
            guard memory.tick >= dawn else { return false }
            if let id = memory.other, memory.kind != .loss { return state.lineage.person(id) != nil }
            return true
        }
        if let memory = memories.max(by: { $0.strength * $0.confidence < $1.strength * $1.confidence }) {
            return CognitionIssue(kind: .consolidation, priority: 40 + memory.strength / 10,
                                  partner: memory.kind == .loss ? nil : memory.other, evidence: CognitionEvidence(memory))
        }
        guard mind.intention.stalled > 0 || mind.emotions.loneliness > 30 ||
              mind.emotions.worry > 30 || mind.intention.progress > 0 else { return nil }
        return CognitionIssue(kind: .tomorrow, priority: 32)
    }
}
