import Foundation

/// Compare the screen's read model with real settlements in a private
/// village. Alternate direct model calls and the ordinary rules. No view
/// has permission to make a decision, spend a portion or advance time.
@main @MainActor
enum StoryJournalTests {
    static let streets = District(StreetPanel.allCases)

    static func main() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        var state = VillageState(seed: 71, streets: streets)
        state.setPace(.generations)
        try VillageLedger(directory: directory).commit(state, events: [])
        let owner = try VillageStore(support: directory)
        let first = try owner.restore(streets: streets)
        precondition(state == first && JournalBook(first, archive: owner.archive).timeline.isEmpty)
        var requests = 0, receipts = [Receipt]()
        var returned = 0, passedOn = 0, learned = 0, ruled = 0
        var preview: JournalBook?
        for _ in 0..<(48 * 64) {
            if let request = StoryRequest(state) {
                requests += 1
                if requests.isMultiple(of: 2), let label = PersonalGoals.rank(request.goals),
                   let proposal = request.choice(at: label) { state.record(proposal) }
            }
            receipts += state.advance(NeighbourShift.midpoint, streets: streets)
            if state.date.hour == 6 && state.date.minute == 0 {
                owner.save(state, receipts) { preconditionFailure("Story journal save failed") }
                owner.flush()
                receipts.removeAll()
            }
            guard let current = state.stories.current else { continue }
            let book = JournalBook(state, archive: owner.archive)
            if state.elapsed < current.tick {
                precondition(!book.visits(of: current.cast[0]).contains(current))
                continue
            }
            precondition(state.valid && book.complete)
            precondition(book.visits(of: current.cast[0]).first == current)
            precondition(book.visits(of: current.cast[1]).first == current)
            let words = book.story(current)
            precondition(current.cast.allSatisfy { words.contains(book.name($0)) })
            if current.learned {
                precondition(current.source == "On-device model")
                learned += 1
            } else {
                precondition(current.source == "Village rules")
                ruled += 1
            }
            if let previous = book.earlierGift(current) {
                precondition(current.cause == previous.id && previous.cast[1] == current.cast[0])
                precondition(words.contains(JournalBook.date(previous.day)))
                precondition(words.contains(book.name(previous.cast[0])))
                let trail = book.giftTrail(endingAt: current)
                precondition(trail.last == current && trail.count >= 2)
                precondition(zip(trail, trail.dropFirst()).allSatisfy { $0.id == $1.cause && $0.day < $1.day })
                if current.kind == .repay { returned += 1 } else { passedOn += 1 }
                if current.day >= 180 && (preview == nil || (current.kind == .share && current.learned)) {
                    preview = book
                }
            }
            check(book)
        }
        precondition(returned > 0 && passedOn > 0 && learned > 0 && ruled > 0)
        let restored = try owner.restore(streets: streets)
        precondition(restored == state)
        let saved = JournalBook(restored, archive: owner.archive)
        check(saved)
        precondition(saved.complete && saved.entries.count == state.lineage.lastEvent)
        precondition(saved.timeline.count == saved.entries.count + VillageStories.capacity)
        if CommandLine.arguments.count == 3 { try render(preview ?? saved) }
        print("Journal links", returned, "returns,", passedOn, "onward gifts,", learned, "ranked,", ruled, "by rule")
    }

    private static func check(_ book: JournalBook) {
        let state = book.state, timeline = book.timeline
        precondition(Set(timeline.map(\.id)).count == timeline.count)
        precondition(timeline.map(\.day) == timeline.map(\.day).sorted(by: >))
        precondition(timeline.filter(JournalFilter.family.includes).count == book.entries.count)
        precondition(timeline.filter(JournalFilter.social.includes).count == state.stories.history.count)
        precondition(timeline.filter(JournalFilter.help.includes).count == state.stories.history.filter {
            $0.kind.transfers
        }.count)
        for villager in state.lineage.people {
            let id = villager.id
            precondition(!villager.disposition.isEmpty)
            precondition(state.homes.account(for: id)?.home == villager.home)
            precondition(book.memories(of: id).allSatisfy { book.resident($0.owner)?.id == id })
            let ties = book.closest(to: id)
            let weights = ties.map { state.lineage.affinity(id, toward: $0.id) }
            precondition(weights == weights.sorted(by: >))
        }
    }
}
