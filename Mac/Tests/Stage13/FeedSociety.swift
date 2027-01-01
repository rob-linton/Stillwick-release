import Foundation

extension FeedChecks {
    /// Scripted choices exercise the real admission, calendar, history and
    /// formatting paths. These lines are layout fixtures, never MLX evidence.
    static func checkSociety() -> JournalBook {
        let streets = District(StreetPanel.allCases)
        var town = VillageState(seed: 71, streets: streets)
        var best: JournalBook?
        var score = 0
        var trace = FeedTrace()
        precondition(trace.read(town).isEmpty && PublicExchange.recent(in: town).isEmpty)
        precondition(JournalNetwork([], focus: nil).ties.isEmpty)
        var history = JournalLiveHistory(town.bulletins)
        var sawCalendar = false, sawResponse = false

        for step in 0..<(48 * 5) {
            town.advance(NeighbourShift.midpoint, streets: streets)
            let current = trace.read(town)
            if let event = town.social.events.last, event.tick == town.elapsed && event.status == .kept {
                sawCalendar = true
                precondition(current.last == FeedChange.commitment(event, in: town.lineage))
            }
            let choices = CognitionOpportunity.candidates(in: town)
            let next = choices.first { $0.kind == .response || $0.kind == .reply } ??
                choices.first { $0.kind.isConversation } ?? choices.first
            if let next {
                let turn = next.kind == .initiative || next.kind == .exchange
                let words = turn ? "Would you join me for tea by the river?" : "Yes, I would love that!"
                let offer = next.makeRecord(in: town, choice: 0, aim: .connect, model: "Qwen3 14B",
                                            line: step % 9 == 0 ? nil : words)!
                if !sawResponse && next.kind.isConversation {
                    var delayed = town, late = trace
                    delayed.advance(1, streets: streets)
                    _ = late.read(delayed)
                    precondition(delayed.applyReflection(offer))
                    if let change = delayed.social.events.last, change.tick == town.elapsed {
                        precondition(late.read(delayed).last == FeedChange.commitment(change, in: delayed.lineage))
                    }
                }
                precondition(town.applyReflection(offer))
                let cards = trace.read(town)
                let rows = JournalLiveLine.reflections(town)
                precondition(cards.count <= 2 && cards == trace.read(town))
                precondition(Set(rows.map(\.id)).count == rows.count)
                precondition(!cards.contains { $0.text.contains(words) } && !rows.contains { $0.text.contains(words) })
                if let event = town.social.events.last, event.tick == town.elapsed,
                   let change = FeedChange.commitment(event, in: town.lineage) {
                    precondition(cards.last == change && FeedChange.recent(town).last == change)
                    precondition(rows.last?.text == change.text)
                    precondition(!FeedDrawing.lines(change.text).isEmpty)
                    let prior = history.lines
                    history.hold()
                    history.receive(reflections: rows)
                    precondition(history.lines == prior && history.waiting)
                    history.follow()
                    precondition(history.lines.last?.text == change.text)
                    if event.status == .accepted { sawResponse = true }
                }
            }
            let pairs = PublicExchange.recent(in: town)
            let turns = pairs.flatMap(\.turns).sorted { $0.tick < $1.tick }
            precondition(turns.map(\.words) == town.reflections.compactMap(\.line))
            guard !town.social.knowledge.isEmpty, let first = pairs.first, first.turns.count > 1,
                  first.outcome(in: town) != nil, town.social.commitments.contains(where: { $0.status == .kept }) else {
                continue
            }
            let network = JournalNetwork(town.social.relationships, focus: nil)
            let latest = town.social.events.last?.status
            let rank = min(6, network.ties.count) * 10 + min(4, first.turns.count) +
                (latest == .kept ? 35 : latest == .accepted ? 20 : 0)
            if rank > score {
                let copy = JournalBook(town, archive: nil)
                if copy.complete { score = rank; best = copy }
            }
        }
        guard let best else { preconditionFailure("Expected a paired conversation, report and completed arrangement") }
        precondition(sawCalendar && sawResponse && best.state.valid)
        let graph = JournalNetwork(best.state.social.relationships, focus: Int.max)
        precondition(graph.ties.count > 1 && graph.ties.allSatisfy { $0.actor == graph.actors.first })
        let many = JournalNetwork((1...9).map { SocialTie(actor: 0, partner: $0, tick: $0) }, focus: 0)
        precondition(many.page(containing: 2) == 1 && many.page(containing: 9) == 0)
        precondition(many.ties.first?.actor == 0 && !many.actors.contains(9))
        print("Society replay passed with", graph.ties.count, "directed ties in the first circle,",
              best.state.social.knowledge.count, "reports and", best.state.social.commitments.count, "arrangements")
        return best
    }
}
