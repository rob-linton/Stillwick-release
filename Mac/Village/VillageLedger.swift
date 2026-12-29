import Darwin
import Foundation
import SQLite3

/// SQLite and the exclusive writer lease stay on the app's storage queue.
/// No process writes into the screen saver's preferences or its container.
final class VillageLedger {
    enum Failure: Error { case busy, sqlite(Int32), invalid, stale }
    private var db: OpaquePointer?
    private var lease: Int32 = -1
    private var previous: VillageState?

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

    func restore() throws -> VillageState? {
        var query: OpaquePointer?
        try check(sqlite3_prepare_v2(db, "SELECT state FROM village WHERE id=1", -1, &query, nil))
        defer { sqlite3_finalize(query) }
        let status = sqlite3_step(query)
        if status == SQLITE_DONE { return nil }
        guard status == SQLITE_ROW, (1...65536).contains(sqlite3_column_bytes(query, 0)),
              let bytes = sqlite3_column_blob(query, 0) else { throw Failure.invalid }
        let data = Data(bytes: bytes, count: Int(sqlite3_column_bytes(query, 0)))
        let state = try JSONDecoder().decode(VillageState.self, from: data)
        guard state.valid else { throw Failure.invalid }
        previous = state
        return state
    }

    func commit(_ state: VillageState, events: [Receipt]) throws {
        guard state.valid else { throw Failure.invalid }
        if let previous {
            if state == previous { return }
            guard state.village == previous.village, state.elapsed > previous.elapsed else { throw Failure.stale }
        }
        let bytes = try JSONEncoder().encode(state)
        try run("BEGIN IMMEDIATE")
        do {
            for item in events {
                // The event is a closed enum. Its key also rejects a stale replay.
                try run("INSERT INTO deliveries VALUES (\(item.round),'\(item.event.rawValue)',\(item.tick))")
            }
            if state.round > 128 && !events.isEmpty {
                try run("DELETE FROM deliveries WHERE trip < \(state.round - 128)")
            }
            var query: OpaquePointer?
            try check(sqlite3_prepare_v2(db, "INSERT OR REPLACE INTO village VALUES(1,?)", -1, &query, nil))
            defer { sqlite3_finalize(query) }
            try bytes.withUnsafeBytes { raw in
                try check(sqlite3_bind_blob(query, 1, raw.baseAddress, Int32(bytes.count), nil))
                let result = sqlite3_step(query)
                if result != SQLITE_DONE { throw Failure.sqlite(result) }
            }
            try run("COMMIT")
            previous = state
        } catch {
            try? run("ROLLBACK")
            throw error
        }
    }
}
