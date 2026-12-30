/// The saver shows applied model choices and their consequences. The
/// companion keeps the full chronological journal.
struct FeedChange: Equatable {
    enum Source: String {
        case choice = "AI decision"
        case effect = "State change"
        case learning = "Mind update"
        case forecast = "AI forecast"
    }
    let tick: Int
    let source: Source
    let text: String

    init(_ tick: Int, _ source: Source, _ text: String) {
        self.tick = tick
        self.source = source
        self.text = text
    }
}

/// Observe only completed village revisions. A pending prediction can
/// expire, or lose its appointment before the new hour opens. Neither
/// the performance meter nor the act of drawing counts as a decision.
struct FeedTrace {
    private var prior: VillageState?
    private(set) var cards = [FeedChange]()

    mutating func read(_ state: VillageState) -> [FeedChange] {
        let revision = state.neighbourhood.revision
        if let prior, prior.village == state.village, state.elapsed >= prior.elapsed {
            if revision == prior.neighbourhood.revision { return cards }
            if revision == prior.neighbourhood.revision + 1 {
                let tick = revision * NeighbourShift.midpoint
                let entry = FeedChange.decision(state, at: tick)
                    ?? FeedChange.effect(state, since: prior, at: tick)
                    ?? FeedChange.progress(state, at: tick)
                    ?? FeedChange.learning(state, at: tick)
                if let entry {
                    if cards.count == 2 { cards.removeFirst() }
                    cards.append(entry)
                }
                self.prior = state
                return cards
            }
        }
        // Reopen from retained evidence. Do not subtract across a gap or
        // use a later household balance as the result of an older choice.
        cards = FeedChange.recent(state)
        prior = state
        return cards
    }
}

extension FeedChange {
    static func recent(_ state: VillageState) -> [Self] {
        // Later evidence at the same tick takes precedence. Keep only
        // the two newest distinct timestamps, even during a cold start.
        var rows = [Int: Self]()
        func add(_ row: Self?) {
            guard let row, row.tick <= state.elapsed else { return }
            rows[row.tick] = row
            if rows.count > 2, let oldest = rows.keys.min() { rows.removeValue(forKey: oldest) }
        }
        for entry in state.post.log { add(progress(state, entry)) }
        for goal in state.post.goals where goal.learned { add(ambition(goal, state.lineage)) }
        for event in state.stories.history where event.learned { add(encounter(event, state.lineage)) }
        let current = state.neighbourhood.revision * NeighbourShift.midpoint
        let opening = current - current % NeighbourShift.duration
        add(decision(state, at: opening))
        return rows.values.sorted { $0.tick < $1.tick }
    }
}
