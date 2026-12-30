import Foundation

extension FeedChecks {
    static func checkChanges() -> ([FeedChange], AIPerformance) {
        checkDelayedChoice()
        // Identical appointments can come from rules. None of those are
        // evidence that the on-device worker changed the village.
        var trace = FeedTrace()
        for panels: [StreetPanel] in [[.market], [.market, .east], StreetPanel.allCases] {
            let district = District(panels)
            var rules = VillageState(seed: 71, streets: district)
            rules.setPace(.generations)
            for _ in 0..<(48 * 4) {
                rules.advance(NeighbourShift.midpoint, streets: district)
                precondition(trace.read(rules).isEmpty)
            }
        }
        var rows = [FeedChange](), sample = [FeedChange](), hours = Set<Int>()
        var prior: VillageState?
        let performance = FeedTiming.replay(days: 30) { state in
            defer { prior = state }
            let cards = trace.read(state)
            precondition(trace.read(state) == cards && cards.count <= 2)
            guard let row = cards.last, row.tick == state.elapsed else { return }
            if let previous = rows.last {
                precondition(cards.first == previous && previous.tick < row.tick)
            }
            rows.append(row)
            precondition(row.text.utf8.count <= 96 && !row.text.isEmpty)
            if row.source == .choice {
                hours.insert(state.date.hour)
                precondition(state.date.minute == 0)
                var restarted = FeedTrace()
                precondition(restarted.read(state).last == row)
            }
            if let prior, state.date.hour == 19, state.date.minute == 30,
               let tea = state.neighbourhood.society.invitation, tea.provider == TeaRanker.version,
               let host = state.lineage.holder(.tea), let guest = state.lineage.holder(tea.guest.role) {
                let old = prior.lineage.affinity(host.id, toward: guest.id)
                let new = state.lineage.affinity(host.id, toward: guest.id)
                guard new > old else { return }
                precondition(row.source == .effect && row.text.contains("from \(old) to \(new)"))
                precondition(row.text.contains(host.name) && row.text.contains(guest.name))
                precondition(FeedChange.effect(state, since: nil, at: row.tick) == nil)
                if sample.isEmpty && rows.count >= 3 && cards.first?.source == .choice {
                    sample = Array(rows.suffix(3))
                }
            }
        }
        let choices = rows.filter { $0.source == .choice }.count
        print("AI decisions", choices, "state changes", rows.count - choices, "decision hours", hours.sorted())
        precondition(hours.isSuperset(of: [6, 7, 10, 12, 15, 18, 19, 20]))
        precondition(sample.count == 3 && rows.count > choices)
        return (sample, performance)
    }

    // A label accepted by the owner arrives later in the saver. The
    // booked outcome must be identical, even with repeated renewals.
    private static func checkDelayedChoice() {
        let streets = District([.market, .east])
        var state = VillageState(seed: 71, streets: streets)
        state.advance(25 * NeighbourShift.midpoint, streets: streets)
        // Equal scores are a legitimate abstention. Wait for a real
        // winner instead of treating the fallback as a model selection.
        for _ in 0..<10 {
            if let request = TeaRequest(state), TeaWorker.rank(request.options) != nil { break }
            state.advance(48 * NeighbourShift.midpoint, streets: streets)
        }
        guard let request = TeaRequest(state), let label = TeaWorker.rank(request.options)
        else { preconditionFailure("No tea decision in the replay") }
        var owner = VillageAgent(state, streets: streets), saver = owner
        owner.start(0, streets: streets)
        saver.start(0, streets: streets)
        precondition(owner.accept(request, label: label))
        let token = owner.state.neighbourhood.society.invitation!.signal!
        var a = FeedTrace(), b = FeedTrace()
        precondition(a.read(owner.state).isEmpty && b.read(saver.state).isEmpty)
        for second in 1...30 {
            owner.update(Double(second))
            saver.update(Double(second))
            if second == 11 {
                saver.project(token)
                saver.project(token)
                precondition(b.read(saver.state).isEmpty)
            }
            guard second == 15 || second == 30 else { continue }
            let cards = a.read(owner.state)
            precondition(!cards.isEmpty && b.read(saver.state) == cards)
        }
        precondition(FeedChange.effect(saver.state, since: state, at: saver.state.elapsed) == nil)
    }
}
