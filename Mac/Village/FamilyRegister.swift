import Foundation
import SQLite3

/// Append-only civil register. The saver receives only the living cohort
/// and a short tail of events. No portrait or drawing is stored here.
extension VillageLedger {
    func prepareRegister() throws {
        try run("""
            CREATE TABLE IF NOT EXISTS people (
                id INTEGER PRIMARY KEY, birth INTEGER NOT NULL, appearance INTEGER NOT NULL,
                parent1 INTEGER, parent2 INTEGER, entry BLOB NOT NULL
            );
            CREATE TABLE IF NOT EXISTS milestones (
                id INTEGER PRIMARY KEY, day INTEGER NOT NULL, kind TEXT NOT NULL,
                subject INTEGER NOT NULL, other INTEGER, cause INTEGER, entry BLOB NOT NULL
            );
            CREATE UNIQUE INDEX IF NOT EXISTS one_service ON milestones(cause)
                WHERE kind='funeral';
            """)
    }

    private func insert(_ sql: String, entry: some Encodable) throws {
        var statement: OpaquePointer?
        try check(sqlite3_prepare_v2(db, sql, -1, &statement, nil))
        defer { sqlite3_finalize(statement) }
        let data = try JSONEncoder().encode(entry)
        try data.withUnsafeBytes { bytes in
            try check(sqlite3_bind_blob(statement, 1, bytes.baseAddress, Int32(bytes.count), nil))
            let status = sqlite3_step(statement)
            guard status == SQLITE_DONE else { throw Failure.sqlite(status) }
        }
    }

    func register(_ state: VillageState, from prior: VillageState?, first: Int) throws {
        func id(_ value: Int?) -> String { value.map(String.init) ?? "NULL" }
        let lineage = state.lineage
        let previous = prior?.lineage.lastEvent ?? 0
        // Refuse a gap, including an offline caller trying to commit too
        // many years in one go. Live owners save at every half hour.
        guard lineage.nextID >= first, lineage.lastEvent >= previous,
              lineage.lastEvent - previous <= state.life.recent.count,
              lineage.day >= (prior?.lineage.day ?? 0) else { throw Failure.stale }
        if first < lineage.nextID {
            let incoming = lineage.people.filter { $0.id >= first }
            guard incoming.count == lineage.nextID - first else { throw Failure.invalid }
            for p in incoming {
                let parent1 = id(p.parents.first), parent2 = id(p.parents.dropFirst().first)
                try insert("INSERT INTO people VALUES (\(p.id),\(p.birth),\(p.appearance),\(parent1),\(parent2),?)", entry: p)
            }
        }
        guard lineage.lastEvent > previous else { return }
        for event in state.life.recent where event.id > previous {
            try insert("""
                INSERT INTO milestones VALUES (\(event.id),\(event.day),'\(event.kind.rawValue)',
                    \(event.subject),\(id(event.other)),\(id(event.cause)),?)
                """, entry: event)
        }
    }

    /// Birth dates, appearance and parentage must survive changes of
    /// profession. Check the active cohort using indexed lookups.
    private func verifyIdentities(_ people: [Villager]) throws {
        var query: OpaquePointer?
        let sql = "SELECT birth,appearance,parent1,parent2 FROM people WHERE id=?"
        try check(sqlite3_prepare_v2(db, sql, -1, &query, nil))
        defer { sqlite3_finalize(query) }
        func number(_ column: Int32) -> Int? {
            guard sqlite3_column_type(query, column) == SQLITE_INTEGER else { return nil }
            return Int(sqlite3_column_int64(query, column))
        }
        for person in people {
            try check(sqlite3_bind_int64(query, 1, Int64(person.id)))
            guard sqlite3_step(query) == SQLITE_ROW, number(0) == person.birth, number(1) == person.appearance,
                  number(2) == person.parents.first, number(3) == person.parents.dropFirst().first
            else { throw Failure.invalid }
            try check(sqlite3_reset(query))
        }
    }

    /// Check continuity and compare the tail once at launch. SQLite's
    /// integer keys and uniqueness constraints reject duplicate entries.
    struct RegisterHeader: Decodable { let schema: Int }

    func verifyRegister(_ state: VillageState?, migrating: Bool = false) throws -> Int {
        var query: OpaquePointer?
        let totals = """
            SELECT count(*),coalesce(max(id),-1), (SELECT count(*) FROM milestones),
                   (SELECT coalesce(max(id),0) FROM milestones) FROM people
            """
        try check(sqlite3_prepare_v2(db, totals, -1, &query, nil))
        defer { sqlite3_finalize(query) }
        guard sqlite3_step(query) == SQLITE_ROW else { throw Failure.invalid }
        let people = Int(sqlite3_column_int64(query, 0)), events = state?.lineage.lastEvent ?? 0
        guard sqlite3_column_int64(query, 1) == people - 1, sqlite3_column_int64(query, 2) == events,
              sqlite3_column_int64(query, 3) == events else { throw Failure.invalid }
        guard let state else {
            guard people == 0 else { throw Failure.invalid }
            return 0
        }
        // A pre-family save is populated lazily on the first admitted tick.
        if migrating {
            guard people == 0, events == 0, state.lineage.day == 0 else { throw Failure.invalid }
            return 0
        }
        guard people == state.lineage.nextID else { throw Failure.invalid }
        try verifyIdentities(state.lineage.people)
        var tail: OpaquePointer?
        let sql = "SELECT entry FROM milestones ORDER BY id DESC LIMIT 32"
        try check(sqlite3_prepare_v2(db, sql, -1, &tail, nil))
        defer { sqlite3_finalize(tail) }
        for expected in state.life.recent.reversed() {
            guard sqlite3_step(tail) == SQLITE_ROW, (1...2048).contains(sqlite3_column_bytes(tail, 0)),
                  let bytes = sqlite3_column_blob(tail, 0) else { throw Failure.invalid }
            let data = Data(bytes: bytes, count: Int(sqlite3_column_bytes(tail, 0)))
            guard try JSONDecoder().decode(LifeEvent.self, from: data) == expected else { throw Failure.invalid }
        }
        return people
    }
}
