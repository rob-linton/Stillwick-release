import Foundation
import SQLite3

/// Accelerate a day of admitted time. One branch takes large steps in
/// memory. The other samples the actual clock, closes its temporary ledger
/// every ten minutes, then resumes with a fresh monotonic origin.
@main
struct LongReplayTests {
    enum Failure: Error { case restore, journal }
    static let layouts: [District] = [
        .east, [.west, .east], .west, [], [.west, .marketHidden],
        [.east, .marketHidden], [.east, .west, .marketHidden]
    ]

    static func main() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        var expected = VillageState(seed: 71, streets: layouts[0])
        try VillageLedger(directory: root).commit(expected, events: [])
        var history = [Receipt]()
        for session in 0..<144 {
            try run(session, root, expected: &expected, history: &history)
            guard try VillageLedger(directory: root).restore() == expected else { throw Failure.restore }
            if session % 12 == 11 {
                try compareJournal(root, with: history, round: expected.round)
            }
        }
        let date = expected.date
        precondition(expected.elapsed == 86_400 * VillageClock.rate)
        precondition(date.day == 121 && date.hour == 6 && date.minute == 0)
        precondition(expected.goods.forge == 4 * history.filter { $0.event == .received }.count)
        precondition(expected.round > 128 * 3 && expected.goods.balanced)
        print("24 admitted hours, 144 restarts,", expected.round, "rounds,", history.count,
              "transfers and 12 journal comparisons through compaction passed")
    }

    private static func run(_ session: Int, _ root: URL, expected: inout VillageState,
                            history: inout [Receipt]) throws {
        let ledger = try VillageLedger(directory: root)
        guard let saved = try ledger.restore(), saved == expected else { throw Failure.restore }
        var owner = VillageAgent(saved, streets: [])
        // Alternate a reboot-like small uptime with a week of absence.
        var now = session.isMultiple(of: 2) ? 4.0 : 604_800.0
        var pending = [Receipt]()
        for (index, seconds) in [172, 164, 264].enumerated() {
            let streets = layouts[(session * 3 + index) % layouts.count]
            expected.redirect(streets)
            let transfers = expected.advance(seconds * VillageClock.rate, streets: streets)
            owner.start(now, streets: streets)
            var observed = [Receipt]()
            for pair in 0..<(seconds / 2) {
                // First sample lands between ticks. Each pair totals two
                // exact seconds, without rounding a tick at the checkpoint.
                observed += owner.update(now + 0.375)
                now += 2
                observed += owner.update(now)
                if pair == 10 {
                    now += 30
                    let skipped = owner.update(now)
                    precondition(skipped.isEmpty)
                }
            }
            precondition(owner.state == expected && expected.valid && observed == transfers)
            for event in transfers {
                let n = history.count
                precondition(event.round == n / 3 && event.tick > (history.last?.tick ?? 0))
                precondition(event.event == [BreadEvent.offered, .received, .packed][n % 3])
                history.append(event)
            }
            pending += observed
        }
        let stopped = owner.update(now, pausing: true)
        let later = owner.update(now + 604_800)
        precondition(stopped.isEmpty && later.isEmpty && !owner.clock.living && owner.state == expected)
        // Group writes to exercise multi-round compaction without thousands
        // of real disk syncs. Normal playback commits each transfer.
        try ledger.commit(owner.state, events: pending)
    }

    /// Compare every retained row, including exact times from older rounds.
    private static func compareJournal(_ root: URL, with history: [Receipt], round: Int) throws {
        var db: OpaquePointer?, query: OpaquePointer?
        let path = root.appendingPathComponent("Village.sqlite").path
        defer { sqlite3_finalize(query); sqlite3_close(db) }
        let sql = "SELECT trip,event,tick FROM deliveries ORDER BY tick"
        guard sqlite3_open_v2(path, &db, SQLITE_OPEN_READONLY, nil) == SQLITE_OK,
              sqlite3_prepare_v2(db, sql, -1, &query, nil) == SQLITE_OK else { throw Failure.journal }
        for item in history.dropFirst(3 * max(0, round - 128)) {
            guard sqlite3_step(query) == SQLITE_ROW,
                  sqlite3_column_int64(query, 0) == item.round,
                  let event = sqlite3_column_text(query, 1), String(cString: event) == item.event.rawValue,
                  sqlite3_column_int64(query, 2) == item.tick else { throw Failure.journal }
        }
        guard sqlite3_step(query) == SQLITE_DONE else { throw Failure.journal }
    }
}
