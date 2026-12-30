import Foundation

extension MorningJournalTests {
    static func verify(_ book: JournalBook) {
        let ledger = book.state.post
        let dates = book.morningStories.map { book.records(for: $0.id).last?.tick ?? $0.start }
        precondition(dates == dates.sorted(by: >))
        precondition(Set(book.morningStories.map(\.id)) == Set(ledger.goals.map(\.id)))
        for goal in ledger.goals {
            var bookmark = JournalBookmark()
            precondition(bookmark.follow(.involving(goal.owner)) == .stories && bookmark.resident == goal.owner)
            precondition(book.intentions(of: goal.owner).contains(goal))
            precondition(book.intentions(of: goal.partner).contains(goal))
            precondition(book.wish(goal).contains(book.name(goal.owner)) && book.wish(goal).contains(book.name(goal.partner)))
            precondition(goal.choiceSource == (goal.learned ? "On-device model" : "Village rules"))
            precondition(goal.settlement.hasPrefix("Paid ") == (goal.status == .fulfilled && goal.cost > 0))
            let records = book.records(for: goal.id)
            precondition(records.allSatisfy { $0.goal == goal.id && $0.tick <= book.state.elapsed &&
                !book.report($0, goal: goal).isEmpty })
            let moments = JournalMoment.group(records)
            precondition(moments.flatMap(\.facts) == records)
            precondition(Set(moments.map(\.tick)).count == moments.count)
            let links = moments.compactMap(\.firstMention)
            precondition(Set(links) == Set(records.compactMap(\.letter)) && Set(links).count == links.count)
            precondition(records.map(\.tick) == records.map(\.tick).sorted())
            precondition(bookmark.follow(.ambition(goal.id)) == .ambitions && bookmark.goal == goal.id)
            for item in book.correspondence(for: goal.id) {
                precondition(bookmark.follow(.letter(item.id)) == .post && bookmark.letter == item.id)
                precondition(bookmark.follow(.story(item.goal)) == .stories && bookmark.goal == goal.id)
                if let id = item.replyTo {
                    guard let original = book.original(of: item) else { preconditionFailure("Unlinked reply") }
                    precondition(original.id == id && original.recipient == item.sender && original.sender == item.recipient)
                    precondition(original.goal == item.goal && original.start < item.start)
                } else {
                    precondition(book.original(of: item) == nil)
                }
                let steps = book.records(for: goal.id, letter: item.id)
                precondition(steps == records.filter { $0.letter == item.id })
                if item.phase == .written || item.phase == .sorted || item.phase == .posted || item.phase == .flying {
                    precondition(!steps.contains { $0.step == .delivered || $0.step == .read })
                }
            }
        }
    }
}
