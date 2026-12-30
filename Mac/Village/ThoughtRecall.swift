/// Retrieve only memories that could bear on one or more current options.
/// A work site can be recalled without disclosing its other visitors.
struct ThoughtRecall {
    let selected: [MindMemory]
    let evidence: [[Int]]

    init(mind: ResidentMind, actions: [MindChoice.Opportunity], state: VillageState) {
        let tick = state.neighbourhood.revision * NeighbourShift.midpoint
        var candidates = [(memory: MindMemory, labels: [Int], score: Int)]()
        for memory in mind.memories {
            guard memory.tick > 0, memory.tick <= tick, memory.tick.isMultiple(of: NeighbourShift.midpoint) else { continue }
            let labels = actions.indices.filter { Self.matches(memory, actions[$0]) }
            guard !labels.isEmpty else { continue }
            let days = (tick - memory.tick) / ThoughtRecord.day
            let recent = max(0, 36 - 4 * days)
            let important = memory.strength / 3 + memory.confidence / 5 + min(6, memory.count)
            let relevant = labels.contains { actions[$0].aim == memory.purpose || actions[$0].aim == mind.intention.kind }
            candidates.append((memory, labels, recent + important + (relevant ? 16 : 0)))
        }
        candidates.sort { $0.score == $1.score ? $0.memory.tick > $1.memory.tick : $0.score > $1.score }
        var marks = Array(repeating: [Int](), count: actions.count)
        var chosen = [MindMemory]()
        // Cover distinct options before using any remaining places for
        // repeated encounters. A tick is the finest available source ID.
        for cover in [true, false] {
            for row in candidates where chosen.count < ThoughtRecord.memoryLimit {
                if cover && row.labels.allSatisfy({ !marks[$0].isEmpty }) { continue }
                if chosen.contains(where: { $0.tick == row.memory.tick }) { continue }
                chosen.append(row.memory)
                for i in row.labels { marks[i].append(row.memory.tick) }
            }
        }
        selected = chosen
        evidence = marks
    }

    private static func matches(_ memory: MindMemory, _ action: MindChoice.Opportunity) -> Bool {
        if let site = memory.site { return site == action.site }
        if let other = memory.other { return other == action.other }
        return memory.kind == .shortage && (action.price > 0 || action.portion || action.aim == .provide)
    }
}
