import Foundation

/// Compare the same snapshots as the owner and journal. Direct rankings
/// exercise attribution here. Playback checks separately cover admission.
@main @MainActor
enum MorningJournalTests {
    static let streets = District(StreetPanel.allCases)

    static func main() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        var state = VillageState(seed: 71, streets: streets)
        state.setPace(.generations)
        let empty = JournalBook(state, archive: nil)
        precondition(empty.morningStories.isEmpty && empty.intentions().isEmpty)
        try VillageLedger(directory: directory).commit(state, events: [])
        let owner = try VillageStore(support: directory)
        let opened = try owner.restore(streets: streets)
        precondition(opened == state)
        var receipts = [Receipt](), sample: JournalBook?, flight: JournalBook?
        var chosen = Set<Int>(), ranked = Set<Int>(), replies = Set<Int>(), parcels = Set<Int>()
        var completed = Set<Int>(), delayed = Set<Int>(), flying = Set<Int>()
        for _ in 0..<(48 * 64) {
            if state.date.day.isMultiple(of: 2), let request = GoalRequest(state),
               let label = GoalFeatures.rank(request.options) {
                var agent = VillageAgent(state, streets: streets)
                agent.start(0, streets: streets)
                precondition(agent.accept(request, label: label))
                let pending = JournalBook(agent.state, archive: owner.archive)
                precondition(pending.morningStories == JournalBook(state, archive: owner.archive).morningStories)
                state = agent.state
            }
            receipts += state.advance(NeighbourShift.midpoint, streets: streets)
            if let air = state.post.flight {
                guard let item = state.post.letters.first(where: { $0.id == air.letter }) else {
                    preconditionFailure("The mailbag is missing")
                }
                precondition(item.phase == .flying && item.route == air.route)
                if flight == nil && air.cargo {
                    flight = JournalBook(state, archive: nil)
                    let history = flight!.records(for: item.goal, letter: item.id)
                    precondition(history.last?.step == .departed)
                    precondition(!history.contains { $0.step == .delivered })
                }
                flying.insert(item.id)
            }
            guard state.date.hour == 6 && state.date.minute == 0 else { continue }
            owner.save(state, receipts) { preconditionFailure("Journal replay could not save") }
            owner.flush()
            receipts.removeAll()
            let book = JournalBook(state, archive: owner.archive)
            precondition(book.complete && book.state == state)
            verify(book)
            for goal in state.post.goals {
                chosen.insert(goal.id)
                if goal.learned { ranked.insert(goal.id) }
                if goal.attempts > 0 { delayed.insert(goal.id) }
                if goal.status == .fulfilled { completed.insert(goal.id) }
            }
            for letter in state.post.letters where letter.replyTo != nil {
                replies.insert(letter.id)
                if letter.cargo { parcels.insert(letter.id) }
            }
            if sample == nil && state.post.goals.count >= 6 && state.post.goals.contains(where: { $0.learned }) &&
                state.post.letters.contains(where: { $0.cargo && $0.phase == .read }) {
                sample = book
            }
        }
        let final = try owner.restore(streets: streets)
        precondition(final == state)
        verify(JournalBook(final, archive: owner.archive))
        precondition(!ranked.isEmpty && ranked.count < chosen.count && !delayed.isEmpty && !completed.isEmpty)
        precondition(!parcels.isEmpty && !replies.isEmpty && !flying.isEmpty && chosen.count > state.post.goals.count)
        print("Journal checked", chosen.count, "plans,", ranked.count, "ranked,", delayed.count, "delayed,",
              completed.count, "fulfilled,", replies.count, "linked replies,", parcels.count, "parcels,", flying.count, "flights")
        guard let sample, let flight, let opening = sample.state.post.goals.first else {
            preconditionFailure("Missing snapshots for the post office")
        }
        let latest = JournalBook(final, archive: owner.archive)
        precondition(latest.intentions().allSatisfy { $0.id != opening.id })
        precondition(latest.correspondence(for: opening.id).isEmpty && latest.records(for: opening.id).isEmpty)
        if CommandLine.arguments.count == 3 { try render(sample, empty, flight, latest) }
    }
}
