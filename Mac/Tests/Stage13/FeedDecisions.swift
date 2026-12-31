import Foundation

extension FeedChecks {
    static func checkDecisions() -> JournalBook {
        var trace = FeedTrace()
        var proposals = Set<CognitionStance>()
        var state = FeedAgreements.scene(delivery: true) { town in
            let cards = trace.read(town)
            precondition(cards.count <= 2 && trace.read(town) == cards)
            guard let turn = town.social.turns.last, turn.tick == town.elapsed,
                  town.social.events.last?.tick != turn.tick else { return }
            let row = FeedChange.negotiation(turn, in: town.lineage)!
            precondition(cards.last == row && FeedChange.recent(town).last == row)
            precondition(JournalLiveLine.reflections(town).last?.text == row.text)
            precondition(!FeedDrawing.lines(row.text).isEmpty)
            proposals.insert(turn.stance)
        }
        precondition(proposals.contains(.requestFee) && proposals.contains(.payFee))
        let half = NeighbourShift.midpoint
        let scheduled = state.social.appointment(at: state.elapsed + half)!
        let helper = scheduled.helper!
        precondition(state.homes.transfers.allSatisfy { $0.tick != scheduled.due })
        state.advance(half, streets: FeedAgreements.streets)
        let settled = state.social.appointment(at: state.elapsed)!
        let book = JournalBook(state, archive: nil)
        let trail = JournalDecisionTrail(settled, book: book)
        precondition(state.valid && settled.status == .kept)
        precondition(trail.turns.map(\.stance).suffix(4) == [.delegate, .requestFee, .payFee, .agree])
        precondition(trail.steps.contains { $0.setback })
        precondition(trail.steps.contains { $0.decision?.stance == .requestFee && !$0.alternatives.isEmpty })
        precondition(trail.steps.map(\.tick) == trail.steps.map(\.tick).sorted())
        for turn in trail.turns {
            if let row = state.reflections.first(where: { $0.tick == turn.tick }) {
                precondition(book.reflectionText(row) == turn.decisionText(in: state.lineage))
            }
        }
        let result = FeedChange.commitment(state.social.events.last!, in: state.lineage)!
        precondition(result.text.contains(book.name(helper)) && result.text.contains("paid one coin"))
        precondition(trace.read(state).last == result && FeedChange.recent(state).last == result)
        precondition(JournalLiveLine.reflections(state).last?.text == result.text)
        precondition(state.social.learning.history.contains {
            $0.before != $0.after && FeedChange.lesson($0, in: state.lineage) != nil
        })
        print("Reviewed", trail.steps.count, "steps in a paid delivery, including the blocker, fee and consent")
        return book
    }
}
