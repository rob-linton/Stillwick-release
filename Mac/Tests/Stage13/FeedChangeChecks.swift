import Foundation

extension FeedChecks {
    static func checkChanges() -> ([FeedChange], AIPerformance) {
        checkDelayedChoice()
        checkOutlook()
        // Identical appointments can come from rules. None of those are
        // evidence that the on-device worker changed the village.
        var trace = FeedTrace()
        for panels: [StreetPanel] in [[.market], [.market, .east], StreetPanel.allCases] {
            let district = District(panels)
            var rules = VillageState(seed: 71, streets: district)
            rules.useStage22Policy()
            rules.setPace(.generations)
            var observed = 0, opinions = 0
            for _ in 0..<(48 * 4) {
                rules.advance(NeighbourShift.midpoint, streets: district)
                let cards = trace.read(rules)
                precondition(cards.allSatisfy { $0.source == .learning || $0.source == .views })
                guard let row = cards.last, row.tick == rules.elapsed else { continue }
                if row.source == .views {
                    precondition(rules.council.outlook?.changes.last.map(FeedChange.views) == row)
                    precondition(!row.text.isEmpty && row.text.utf8.count <= 144)
                    opinions += 1
                    continue
                }
                precondition(rules.social.learning.history.contains {
                    FeedChange.lesson($0, in: rules.lineage) == row
                } || rules.minds.changes.contains {
                    $0.tick == row.tick && $0.text(in: rules.lineage) == row.text
                })
                precondition(row.text.utf8.count <= 96 && !row.text.isEmpty)
                observed += 1
            }
            precondition(observed > 0 && opinions > 0)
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
            precondition(row.text.utf8.count <= (row.source == .views ? 144 : 96) && !row.text.isEmpty)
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
        let learning = rows.filter { $0.source == .learning }.count
        precondition(learning > 0)
        print("AI decisions", choices, "state changes", rows.filter { $0.source == .effect }.count,
              "mind updates", learning, "decision hours", hours.sorted())
        precondition(hours.isSuperset(of: [6, 7, 10, 12, 15, 18, 19, 20]))
        precondition(sample.count == 3 && rows.count > choices)
        return (sample, performance)
    }

    // Supply a known mask to isolate the projection from the search.
    // The prediction must be labelled and can appear only once, at 01:00.
    private static func checkOutlook() {
        let district = District([.market, .east])
        var town = VillageState(seed: 71, streets: district)
        let half = NeighbourShift.midpoint
        town.advance(37 * half, streets: district)
        for _ in 0..<6 {
            if let request = OutlookRequest(town), request.contacts.contains(where: { $0.other != nil }) {
                var trace = FeedTrace()
                _ = trace.read(town)
                var agent = VillageAgent(town, streets: district)
                agent.start(0, streets: district)
                precondition(agent.accept(request, mask: 0))
                town = agent.state
                precondition(trace.read(town).last?.source != .forecast)
                town.advance(half, streets: district)
                let card = trace.read(town).last
                precondition(card?.source == .forecast && card?.tick == town.elapsed)
                precondition(card?.text == town.outlook.headline(lineage: town.lineage))
                town.advance(half, streets: district)
                precondition(FeedChange.learning(town, at: town.elapsed)?.source != .forecast)
                town.advance(45 * half, streets: district)
                precondition(town.date.hour == 0 && town.outlook.headline(lineage: town.lineage) == nil)
                return
            }
            town.advance(48 * half, streets: district)
        }
        preconditionFailure("No overnight forecast target in the replay")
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
        let earlier = a.read(owner.state)
        precondition(earlier.allSatisfy { $0.source == .learning || $0.source == .views } && b.read(saver.state) == earlier)
        for second in 1...30 {
            owner.update(Double(second))
            saver.update(Double(second))
            if second == 11 {
                saver.project(token)
                saver.project(token)
                precondition(b.read(saver.state) == earlier)
            }
            guard second == 15 || second == 30 else { continue }
            let cards = a.read(owner.state)
            precondition(!cards.isEmpty && b.read(saver.state) == cards)
        }
        precondition(FeedChange.effect(saver.state, since: state, at: saver.state.elapsed) == nil)
    }
}
