import Darwin
import Foundation
import SQLite3

/// Every experiment gets a fresh, disposable store. Even the child process
/// accepts only a UUID below the temporary directory.
@main
struct RecoveryTests {
    enum Failure: Error { case accepted, mismatch, sqlite, child }
    static let streets: District = [.west, .east]

    static func scratch(_ id: UUID) -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent(id.uuidString)
    }

    static func reject<T>(_ operation: @autoclosure () throws -> T) throws {
        do { _ = try operation() } catch { return }
        throw Failure.accepted
    }

    static func sql(_ root: URL, _ statement: String, interrupt: Bool = false) throws {
        var db: OpaquePointer?
        let file = root.appendingPathComponent("Village.sqlite").path
        defer { sqlite3_close(db) }
        guard sqlite3_open_v2(file, &db, SQLITE_OPEN_READWRITE, nil) == SQLITE_OK,
              sqlite3_exec(db, statement, nil, nil, nil) == SQLITE_OK else { throw Failure.sqlite }
        if interrupt {
            guard sqlite3_db_cacheflush(db) == SQLITE_OK else { throw Failure.sqlite }
            _exit(0)
        }
    }

    /// Checkpoint one tick before the smith takes the tray.
    static func seed(_ root: URL) throws -> VillageState {
        let ledger = try VillageLedger(directory: root)
        var state = VillageState(seed: 71, streets: streets)
        try ledger.commit(state, events: [])
        let offer = state.advance(state.schedule.take - 1, streets: streets)
        try ledger.commit(state, events: offer)
        return state
    }

    static func stale(_ root: URL) throws {
        let before = try seed(root)
        let ledger = try VillageLedger(directory: root)
        let old = VillageState(seed: before.seed, streets: streets, id: before.village)
        try reject(try ledger.commit(old, events: []))
        guard try ledger.restore() == before else { throw Failure.mismatch }
    }

    static func receipt(_ root: URL, missing: Bool) throws {
        let before = try seed(root)
        let ledger = try VillageLedger(directory: root)
        var state = try ledger.restore()!
        let events = state.advance(1, streets: streets)
        let wrong = Receipt(round: 0, event: .received, tick: state.elapsed + 1)
        try reject(try ledger.commit(state, events: missing ? [] : [wrong]))
        guard try ledger.restore() == before else { throw Failure.mismatch }
        try ledger.commit(state, events: events)
        guard try ledger.restore() == state else { throw Failure.mismatch }
    }

    static func corrupt(_ root: URL, _ damage: String) throws {
        _ = try seed(root)
        try sql(root, damage)
        let store = try VillageStore(support: root)
        try reject(try store.restore(streets: streets))
        try reject(try store.restore(streets: streets))
    }

    static func conflict(_ root: URL) throws {
        let before = try seed(root)
        let ledger = try VillageLedger(directory: root)
        var state = try ledger.restore()!
        let pickup = state.advance(1, streets: streets)
        // Another connection changes the row between restore and the
        // queued save. Valid trailing whitespace leaves it decodable.
        try sql(root, "UPDATE village SET state=CAST(state || ' ' AS BLOB)")
        try reject(try ledger.commit(state, events: pickup))
        guard try ledger.restore() == before else { throw Failure.mismatch }
        try ledger.commit(state, events: pickup)
        guard try ledger.restore() == state else { throw Failure.mismatch }
    }

    static func clockJump(_ root: URL) throws {
        let ledger = try VillageLedger(directory: root)
        var state = VillageState(seed: 20, streets: .east)
        let events = state.advance(state.schedule.refill, streets: .east)
        try ledger.commit(state, events: events)
        state.advance(state.schedule.end - state.phase, streets: .east)
        let data = try JSONEncoder().encode(state)
        var payload = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        payload["elapsed"] = state.elapsed + 600
        let forged = try JSONDecoder().decode(VillageState.self, from: JSONSerialization.data(withJSONObject: payload))
        guard forged.valid else { throw Failure.mismatch }
        try reject(try ledger.commit(forged, events: []))
        try ledger.commit(state, events: [])
        guard try ledger.restore() == state else { throw Failure.mismatch }
    }

    static func reload(_ root: URL) throws {
        let before = try seed(root)
        let store = try VillageStore(support: root)
        var next = try store.restore(streets: streets)
        let pickup = next.advance(1, streets: streets)
        let old = VillageState(seed: before.seed, streets: streets, id: before.village)
        store.save(old, []) {}
        store.save(next, pickup) {}
        store.flush()
        guard try store.restore(streets: streets) == before else { throw Failure.mismatch }
        store.save(next, pickup) {}
        store.flush()
        guard try store.restore(streets: streets) == next else { throw Failure.mismatch }
    }

    static func child(_ mode: String, _ root: URL) throws {
        let store = try VillageStore(support: root)
        var state = try store.restore(streets: streets)
        let receipts = state.advance(1, streets: streets)
        guard receipts.map(\.event) == [.received] else { throw Failure.child }
        if mode == "interrupt" {
            // Leave a dirty journal between the receipt and snapshot writes.
            try sql(root, "BEGIN IMMEDIATE; INSERT INTO deliveries VALUES(0,'received',\(state.elapsed))",
                    interrupt: true)
        } else if mode == "quit" {
            store.save(state, receipts) {}
            store.flush()
            _exit(0)
        }
        throw Failure.child
    }

    static func restart(_ root: URL) throws {
        let before = try seed(root)
        var expected = before
        for mode in ["interrupt", "quit"] {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: CommandLine.arguments[0])
            process.arguments = [mode, root.lastPathComponent]
            try process.run()
            process.waitUntilExit()
            guard process.terminationStatus == 0 else { throw Failure.child }
            if mode == "quit" { expected.advance(1, streets: streets) }
            let restored = try VillageStore(support: root).restore(streets: streets)
            guard restored == expected else { throw Failure.mismatch }
        }
    }

    static func compact(_ root: URL) throws {
        let ledger = try VillageLedger(directory: root)
        var state = VillageState(seed: 87, streets: streets)
        try ledger.commit(state, events: [])
        for _ in 0..<133 {
            let plan = state.schedule
            let events = state.advance(plan.refill, streets: streets)
            try ledger.commit(state, events: events)
            state.advance(plan.end - state.phase, streets: streets)
            try ledger.commit(state, events: [])
            guard try ledger.restore() == state else { throw Failure.mismatch }
        }
    }

    static func main() {
        let args = CommandLine.arguments
        if args.count == 3, let id = UUID(uuidString: args[2]) {
            do { try child(args[1], scratch(id)) } catch { print(error); exit(1) }
        }
        let tests: [(String, (URL) throws -> Void)] = [
            ("stale first write after restart", stale),
            ("pickup with missing receipt", { try receipt($0, missing: true) }),
            ("pickup with wrong timestamp", { try receipt($0, missing: false) }),
            ("orphan receipts", { try corrupt($0, "DELETE FROM village") }),
            ("orphan snapshot", { try corrupt($0, "DELETE FROM deliveries") }),
            ("corrupt snapshot", { try corrupt($0, "UPDATE village SET state=zeroblob(65537)") }),
            ("extra batch with balanced totals", { try corrupt($0, """
                UPDATE village SET state=CAST(replace(replace(CAST(state AS TEXT),
                '"baked":24','"baked":48'),'"bakery":20','"bakery":44') AS BLOB)
                """) }),
            ("incorrect history", { try corrupt($0, "UPDATE deliveries SET tick=tick+1") }),
            ("snapshot changed during pickup", conflict),
            ("clock jump between rounds", clockJump),
            ("save after explicit reload", reload),
            ("interrupted and drained writes", restart),
            ("history compaction and fresh batches", compact)
        ]
        var errors = 0
        for (name, check) in tests {
            let root = scratch(UUID())
            defer { try? FileManager.default.removeItem(at: root) }
            do { try check(root) }
            catch {
                print("Failed", name, error)
                errors += 1
            }
        }
        if errors > 0 { exit(1) }
        print(tests.count, "recovery checks passed, including interrupted pickup, quit, restart and compaction")
    }
}
