import Foundation

// From the repository root, compile and run an isolated check with
//   d=Build/Stage09/Journal
//   mkdir -p "$d"
//   xcrun --sdk macosx swiftc -target arm64-apple-macosx15.0 -swift-version 5 -whole-module-optimization \
//     -parse-as-library -Onone Mac/Shared/{StreetPanel,PowerPolicy,InputAge}.swift \
//     Mac/{Resident,Routes,Village,Village/Generations,Scenes}/*.swift Mac/Playback/TeaWorker.swift Mac/Transport/VillageStore.swift \
//     Mac/App/Journal*.swift Mac/Tests/Stage09/Journal*.swift -o "$d/Test"
//   "$d/Test"
// To also save offscreen proof images, use
//   "$d/Test" "$PWD/Build/Stillwick.app" "$PWD/$d"

/// Exercise an isolated owner's register while its writer lease is held.
/// A journal request must not depend on the real village or its playback.
@main @MainActor
enum JournalTests {
    static let streets = District(StreetPanel.allCases)
    static let day = 24 * NeighbourShift.duration

    static func main() throws {
        try checkRepairs()
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        var state = VillageState(seed: 6, streets: streets)
        state.setPace(.generations)
        let start = JournalBook(state, archive: nil)
        precondition(start.complete && start.entries.isEmpty && !FileManager.default.fileExists(atPath: root.path))
        try VillageLedger(directory: root).commit(state, events: [])
        let store = try VillageStore(support: root)
        let restored = try store.restore(streets: streets)
        precondition(restored == state)
        var sawRule = false
        while state.lineage.day < 20*360 {
            var receipts = state.advance(state.elapsed == 0 ? 12*1800 + 900 : day, streets: streets)
            if state.lineage.holder(.baker)?.id == 7, state.lineage.lastEvent > 32,
               state.season == .autumn, let request = TeaRequest(state),
               let label = TeaWorker.rank(request.options), let choice = request.invitation(label: label) {
                state.record(choice)
                receipts += state.advance(2700, streets: streets)
                let before = JournalBook(state, archive: store.archive)
                precondition(before.complete && before.entries.count == state.lineage.lastEvent)
                store.save(state, receipts) { preconditionFailure("Commit failed") }
                store.flush()
                let book = try check(state, store, root)
                precondition(book.entries == before.entries && book.people == before.people)
                precondition(sawRule && book.invitation?.provider == TeaRanker.version && book.teaOutcome != nil)
                precondition(book.sources.allSatisfy { $0.owner == .tea && choice.evidence.contains($0.mark) })
                if CommandLine.arguments.count == 3 { try preview(book: book) }
                print("Pip's register", book.people.count, "residents,", book.entries.count,
                      "milestones,", JournalBook.date(state.lineage.day), book.teaOutcome!)
                try checkArchive(state, store)
                return
            }
            store.save(state, receipts) { preconditionFailure("Commit failed") }
            store.flush()
            if !sawRule, state.neighbourhood.society.invitation?.provider == Invitation.rules {
                let page = JournalBook(state, archive: store.archive)
                precondition(page.teaOutcome != nil && page.invitation?.provider == Invitation.rules)
                sawRule = true
            }
            precondition(state.valid)
        }
        preconditionFailure("Missing succession")
    }

    static func check(_ state: VillageState, _ store: VillageStore, _ root: URL) throws -> JournalBook {
        let file = root.appendingPathComponent("Village.sqlite")
        let data = try Data(contentsOf: file)
        let book = JournalBook(state, archive: store.archive)
        precondition(book.complete && book.entries.count > state.life.recent.count)
        precondition(book.entries.map(\.id) == (1...state.lineage.lastEvent).reversed())
        precondition(book.people.count == state.lineage.nextID && book.people[7]?.trade == .baker)
        precondition(book.history(of: 7).contains { $0.kind == .lesson && $0.amount == 1 })
        precondition(book.history(of: 7).contains { $0.kind == .succession })
        precondition(book.links(book.people[7]!).contains { $0.id == 6 })
        let ties = book.encounters(of: 7)
        precondition(!ties.isEmpty && ties.allSatisfy { state.lineage.bond(7, $0.id)?.dates == $0.dates })
        let wrong = root.appendingPathComponent("unrelated")
        let foreign = VillageState(seed: state.seed, streets: streets)
        try VillageLedger(directory: wrong).commit(foreign, events: [])
        let other = try VillageStore(support: wrong)
        _ = try other.restore(streets: streets)
        let fallback = JournalBook(state, archive: other.archive)
        precondition(!fallback.complete && fallback.entries == Array(state.life.recent.reversed()))
        let after = try Data(contentsOf: file)
        precondition(data == after)
        return book
    }

    static func checkArchive(_ start: VillageState, _ store: VillageStore) throws {
        var state = start
        while state.lineage.day < 48*360 {
            let receipts = state.advance(day, streets: streets)
            store.save(state, receipts) { preconditionFailure("Commit failed") }
            store.flush()
        }
        let history = JournalBook(state, archive: store.archive)
        precondition(history.complete && history.entries.count > 64)
        precondition(history.entries.map(\.id) == (1...state.lineage.lastEvent).reversed())
        precondition(history.people.count == state.lineage.nextID && history.people.count > state.lineage.people.count)
        precondition(history.entries.allSatisfy { !history.story($0).contains("Resident ") })
        precondition(history.history(of: 7).contains { $0.kind == .lesson && $0.amount == 1 })
        // Request pages of the existing archive while the owner is saving.
        let snapshot = state
        let receipts = state.advance(day, streets: streets)
        store.save(state, receipts) { preconditionFailure("Overlapping commit failed") }
        let earlier = JournalBook(snapshot, archive: store.archive)
        precondition(earlier.complete && earlier.entries == history.entries)
        let restored = try store.restore(streets: streets)
        precondition(restored == state)
        print("Archive", history.people.count, "residents,", history.entries.count, "milestones")
    }
}
