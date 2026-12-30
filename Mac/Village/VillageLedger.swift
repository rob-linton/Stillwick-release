import Darwin
import Foundation
import SQLite3

/// SQLite and the exclusive writer lease stay on the app's storage queue.
/// No process writes into the screen saver's preferences or its container.
final class VillageLedger {
    enum Failure: Error { case busy, sqlite(Int32), invalid, stale }
    private static let keepRounds = 128
    private(set) var db: OpaquePointer?
    private var registered = 0
    private var lease: Int32 = -1
    private var previous: Checkpoint?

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
        try prepareRegister()
        try prepareRepairLog()
    }

    deinit {
        if let db { sqlite3_close(db) }
        if lease >= 0 { close(lease) }
    }

    func check(_ status: Int32) throws {
        if status != SQLITE_OK { throw Failure.sqlite(status) }
    }

    func run(_ sql: String) throws {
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
            if item.event == .offered && nextTick != Int.max {
                try Checkpoint.checkPickup(offered: item.tick, received: nextTick)
            }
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
            SELECT CASE WHEN typeof(state)='blob' AND length(state) BETWEEN 1 AND \(VillageState.byteLimit)
                THEN state END FROM village WHERE id=1
            """
        try check(sqlite3_prepare_v2(db, sql, -1, &query, nil))
        defer { sqlite3_finalize(query) }
        let status = sqlite3_step(query)
        if status == SQLITE_DONE {
            try verifyJournal(nil)
            registered = try verifyRegister(nil)
            return nil
        }
        guard status == SQLITE_ROW, let bytes = sqlite3_column_blob(query, 0) else { throw Failure.invalid }
        let data = Data(bytes: bytes, count: Int(sqlite3_column_bytes(query, 0)))
        let state = try JSONDecoder().decode(VillageState.self, from: data)
        let snapshot = try Checkpoint(state, bytes: data)
        try verifyJournal(snapshot)
        let header = try JSONDecoder().decode(RegisterHeader.self, from: data)
        registered = try verifyRegister(state, migrating: header.schema < VillageState.firstFamilySchema)
        previous = snapshot
        return state
    }

    func commit(_ state: VillageState, events: [Receipt]) throws {
        if previous == nil { _ = try restore() }
        if state == previous?.state { return }
        let snapshot = try Checkpoint(state, bytes: JSONEncoder().encode(state))
        if let previous { try snapshot.checkAdvance(from: previous) }
        try run("BEGIN IMMEDIATE")
        do {
            var index = previous?.count ?? 0, lastTick = previous?.state.elapsed ?? 0
            var offered = previous?.pendingOffer
            for item in events {
                // The event is a closed enum. Its key also rejects a stale replay.
                try run("INSERT INTO deliveries VALUES (\(item.round),'\(item.event.rawValue)',\(item.tick))")
                try snapshot.check(item, at: index)
                guard item.tick > lastTick else { throw Failure.invalid }
                if item.event == .offered { offered = item.tick }
                if item.event == .received {
                    try Checkpoint.checkPickup(offered: offered, received: item.tick)
                    offered = nil
                }
                lastTick = item.tick
                index += 1
            }
            guard index == snapshot.count else { throw Failure.invalid }
            if state.round > Self.keepRounds && !events.isEmpty {
                try run("DELETE FROM deliveries WHERE trip < \(state.round - Self.keepRounds)")
            }
            try register(state, from: previous?.state, first: registered)
            try saveRepairs(state, after: previous?.state.elapsed ?? -1)
            try write(snapshot.bytes)
            try run("COMMIT")
            registered = state.lineage.nextID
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
