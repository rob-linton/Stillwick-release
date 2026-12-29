import Darwin
import Foundation
import SQLite3

/// SQLite and the exclusive writer lease stay on the app's storage queue.
/// No process writes into the screen saver's preferences or its container.
final class VillageLedger {
    enum Failure: Error { case busy, sqlite(Int32), invalid, stale }
    private static let keepRounds = 128
    private var db: OpaquePointer?
    private var lease: Int32 = -1
    private var previous: Checkpoint?

    /// Each completed round has exactly three receipts. The phase fixes
    /// how many of the current round's transfers have already happened.
    private struct Checkpoint {
        private static let order: [BreadEvent] = [.offered, .received, .packed]
        let state: VillageState
        let bytes: Data
        let origin, count: Int
        private let times: [Int]
        private let previousRefill: Int

        init(_ state: VillageState, bytes: Data) throws {
            guard state.valid, (1...65536).contains(bytes.count) else { throw Failure.invalid }
            self.state = state
            self.bytes = bytes
            let plan = state.schedule
            origin = state.elapsed - state.phase
            previousRefill = origin - (plan.end - plan.refill)
            times = [plan.offer, plan.take, plan.refill]
            count = state.round * 3 + times.filter { $0 <= state.phase }.count
            let initial = Inventory()
            let batches = 1 + (count / 3) * initial.basket / initial.baked
            guard (state.round == 0 ? origin == 0 : previousRefill > 0),
                  state.goods.baked == batches * initial.baked else { throw Failure.invalid }
        }

        func check(_ item: Receipt, at index: Int) throws {
            guard (0..<count).contains(index), item.round == index / 3,
                  item.event == Self.order[index % 3], item.tick > 0, item.tick <= state.elapsed
            else { throw Failure.invalid }
            if item.round == state.round {
                guard item.tick == origin + times[index % 3] else { throw Failure.invalid }
            } else if item.round == state.round - 1 && item.event == .packed {
                // The last walk home has the same length on every route.
                guard item.tick == previousRefill else { throw Failure.invalid }
            }
        }
    }

    init(directory: URL) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true,
                                                attributes: [.posixPermissions: 0o700])
        let lock = directory.appendingPathComponent("Village.lock").path
        lease = open(lock, O_RDWR | O_CREAT | O_CLOEXEC | O_NOFOLLOW, 0o600)
        guard lease >= 0, flock(lease, LOCK_EX | LOCK_NB) == 0 else { throw Failure.busy }
        guard let path = realpath(directory.path, nil) else { throw Failure.invalid }
        defer { free(path) }
        let file = String(cString: path) + "/Village.sqlite"
        let flags = SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE | SQLITE_OPEN_NOFOLLOW
        try check(sqlite3_open_v2(file, &db, flags, nil))
        try run("CREATE TABLE IF NOT EXISTS village (id INTEGER PRIMARY KEY CHECK(id=1), state BLOB NOT NULL)")
        try run("CREATE TABLE IF NOT EXISTS deliveries (trip INTEGER, event TEXT, tick INTEGER, PRIMARY KEY(trip,event))")
    }

    deinit {
        if let db { sqlite3_close(db) }
        if lease >= 0 { close(lease) }
    }

    private func check(_ status: Int32) throws {
        if status != SQLITE_OK { throw Failure.sqlite(status) }
    }

    private func run(_ sql: String) throws {
        try check(sqlite3_exec(db, sql, nil, nil, nil))
    }

    /// Verify the bounded journal only at load. Later writes check the
    /// delta from the last committed snapshot, even across several rounds.
    private func verifyJournal(_ snapshot: Checkpoint?) throws {
        var query: OpaquePointer?
        let sql = "SELECT trip,event,tick FROM deliveries ORDER BY trip DESC,tick DESC"
        try check(sqlite3_prepare_v2(db, sql, -1, &query, nil))
        defer { sqlite3_finalize(query) }
        let earliest = max(0, (snapshot?.state.round ?? 0) - Self.keepRounds)
        let prior = max(0, earliest - 1)
        var index = snapshot?.count ?? 0, nextTick = Int.max
        while true {
            let result = sqlite3_step(query)
            if result == SQLITE_DONE { break }
            index -= 1
            guard result == SQLITE_ROW, let snapshot, index >= prior * 3,
                  sqlite3_column_type(query, 0) == SQLITE_INTEGER,
                  sqlite3_column_type(query, 1) == SQLITE_TEXT,
                  sqlite3_column_type(query, 2) == SQLITE_INTEGER,
                  sqlite3_column_bytes(query, 1) <= 8,
                  let text = sqlite3_column_text(query, 1),
                  let event = BreadEvent(rawValue: String(cString: text)),
                  event.rawValue.utf8.count == sqlite3_column_bytes(query, 1)
            else { throw Failure.invalid }
            let item = Receipt(round: Int(sqlite3_column_int64(query, 0)), event: event,
                               tick: Int(sqlite3_column_int64(query, 2)))
            guard item.tick < nextTick else { throw Failure.invalid }
            try snapshot.check(item, at: index)
            nextTick = item.tick
        }
        // Compaction runs on transfers. Between the end of a round and
        // the next offer the journal may retain one extra complete round.
        guard index == earliest * 3 || index == prior * 3 else { throw Failure.invalid }
    }

    func restore() throws -> VillageState? {
        previous = nil
        var query: OpaquePointer?
        let sql = """
            SELECT CASE WHEN typeof(state)='blob' AND length(state) BETWEEN 1 AND 65536
                THEN state END FROM village WHERE id=1
            """
        try check(sqlite3_prepare_v2(db, sql, -1, &query, nil))
        defer { sqlite3_finalize(query) }
        let status = sqlite3_step(query)
        if status == SQLITE_DONE {
            try verifyJournal(nil)
            return nil
        }
        guard status == SQLITE_ROW, let bytes = sqlite3_column_blob(query, 0) else { throw Failure.invalid }
        let data = Data(bytes: bytes, count: Int(sqlite3_column_bytes(query, 0)))
        let state = try JSONDecoder().decode(VillageState.self, from: data)
        let snapshot = try Checkpoint(state, bytes: data)
        try verifyJournal(snapshot)
        previous = snapshot
        return state
    }

    func commit(_ state: VillageState, events: [Receipt]) throws {
        if previous == nil { _ = try restore() }
        if state == previous?.state { return }
        let snapshot = try Checkpoint(state, bytes: JSONEncoder().encode(state))
        if let previous {
            let last = previous.state
            guard state.village == last.village, state.seed == last.seed, state.elapsed > last.elapsed,
                  state.round >= last.round,
                  state.round != last.round || (snapshot.origin == previous.origin && state.job.seed == last.job.seed)
            else { throw Failure.stale }
            // If packing was already committed there is no new receipt
            // marking the next origin. Check against the saved walk home.
            if state.round == last.round + 1 && previous.count == state.round * 3 {
                guard snapshot.origin == previous.origin + last.schedule.end else { throw Failure.stale }
            }
        }
        try run("BEGIN IMMEDIATE")
        do {
            var index = previous?.count ?? 0, lastTick = previous?.state.elapsed ?? 0
            for item in events {
                // The event is a closed enum. Its key also rejects a stale replay.
                try run("INSERT INTO deliveries VALUES (\(item.round),'\(item.event.rawValue)',\(item.tick))")
                try snapshot.check(item, at: index)
                guard item.tick > lastTick else { throw Failure.invalid }
                lastTick = item.tick
                index += 1
            }
            guard index == snapshot.count else { throw Failure.invalid }
            if state.round > Self.keepRounds && !events.isEmpty {
                try run("DELETE FROM deliveries WHERE trip < \(state.round - Self.keepRounds)")
            }
            try write(snapshot.bytes)
            try run("COMMIT")
            previous = snapshot
        } catch {
            try? run("ROLLBACK")
            throw error
        }
    }

    private func write(_ data: Data) throws {
        // Do not replace a deleted or changed row with a queued snapshot.
        let sql = previous == nil ? "INSERT INTO village VALUES(1,?)"
            : "UPDATE village SET state=? WHERE id=1 AND state=?"
        try data.withUnsafeBytes { raw in
            try (previous?.bytes ?? Data()).withUnsafeBytes { old in
                var query: OpaquePointer?
                try check(sqlite3_prepare_v2(db, sql, -1, &query, nil))
                defer { sqlite3_finalize(query) }
                try check(sqlite3_bind_blob(query, 1, raw.baseAddress, Int32(raw.count), nil))
                if !old.isEmpty {
                    try check(sqlite3_bind_blob(query, 2, old.baseAddress, Int32(old.count), nil))
                }
                let result = sqlite3_step(query)
                guard result == SQLITE_DONE else { throw Failure.sqlite(result) }
                guard sqlite3_changes(db) == 1 else { throw Failure.stale }
            }
        }
    }
}
