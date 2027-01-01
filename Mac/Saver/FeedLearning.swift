extension FeedChange {
    /// Learning can occur even on a rules-only day. Use a distinct caption
    /// and only a change from this exact tick. A cold start has no prior
    /// observation and retains the saved appointment history instead.
    static func learning(_ state: VillageState, at tick: Int) -> Self? {
        for event in state.social.learning.history.reversed() {
            guard event.tick == tick else { break }
            if let change = lesson(event, in: state.lineage) { return change }
        }
        let date = VillageDate(ticks: tick)
        if date.hour == 1, date.minute == 0, let text = state.outlook.headline(lineage: state.lineage) {
            return Self(tick, .forecast, text)
        }
        for event in state.minds.changes.reversed() where event.tick == tick {
            guard let text = event.text(in: state.lineage) else { continue }
            return Self(tick, .learning, text)
        }
        return nil
    }
}
