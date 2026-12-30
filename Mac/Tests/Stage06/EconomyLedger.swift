import Foundation
import SQLite3

extension EconomyTests {
    enum Failure: Error { case write, restore }

    static func withScratch(_ body: (URL) throws -> Void) throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        try body(root)
    }

    static func rewrite(_ root: URL, object: [String: Any]) throws {
        let path = root.appendingPathComponent("Village.sqlite").path
        let bytes = try JSONSerialization.data(withJSONObject: object)
        var db: OpaquePointer?, query: OpaquePointer?
        defer { sqlite3_finalize(query); sqlite3_close(db) }
        guard sqlite3_open_v2(path, &db, SQLITE_OPEN_READWRITE, nil) == SQLITE_OK,
              sqlite3_prepare_v2(db, "UPDATE village SET state=? WHERE id=1", -1, &query, nil) == SQLITE_OK
        else { throw Failure.write }
        // The v1 fixture predates both the people and event tables.
        if object["schema"] as? Int == 1 {
            guard sqlite3_exec(db, "DROP TABLE milestones; DROP TABLE people", nil, nil, nil) == SQLITE_OK
            else { throw Failure.write }
        }
        try bytes.withUnsafeBytes { data in
            guard sqlite3_bind_blob(query, 1, data.baseAddress, Int32(data.count), nil) == SQLITE_OK,
                  sqlite3_step(query) == SQLITE_DONE else { throw Failure.write }
        }
    }

    private static func migration(_ root: URL) throws {
        var before = VillageState(seed: 71, streets: streets)
        var history = before.advance(3 * day, streets: streets)
        history += before.advance(before.schedule.end - before.phase, streets: streets)
        history += before.advance(before.schedule.take - 1, streets: streets)
        try VillageLedger(directory: root).commit(before, events: history)
        var old = try JSONSerialization.jsonObject(with: JSONEncoder().encode(before)) as! [String: Any]
        old.removeValue(forKey: "neighbourhood")
        old["schema"] = 1
        old.removeValue(forKey: "life")
        try rewrite(root, object: old)
        var migrated = try VillageLedger(directory: root).restore()!
        precondition(migrated.village == before.village && migrated.seed == before.seed && migrated.schema == VillageState.currentSchema)
        precondition(migrated.elapsed == before.elapsed && migrated.phase == before.phase && migrated.job == before.job)
        precondition(migrated.goods == before.goods && migrated.neighbourhood.market.sales == 0)
        precondition(migrated.neighbourhood.revision == before.elapsed / half)
        let events = migrated.advance(1, streets: streets)
        precondition(events.map(\.event) == [.received] && migrated.goods.forge == before.goods.forge + 4)
        try VillageLedger(directory: root).commit(migrated, events: events)
        guard try VillageLedger(directory: root).restore() == migrated else { throw Failure.restore }
        // A partial new save must not fall back to the migration path.
        old["schema"] = 2
        try rewrite(root, object: old)
        do {
            _ = try VillageLedger(directory: root).restore()
            preconditionFailure("Missing household data accepted")
        } catch is DecodingError {}
    }

    private static func boundaries(_ root: URL) throws {
        var state = VillageState(seed: 725, streets: streets)
        var expected = state
        try VillageLedger(directory: root).commit(state, events: [])
        for shift in 0..<24 {
            let boundary = shift * hour + half
            for tick in [boundary - 1, boundary, boundary + 1] {
                let events = state.advance(tick - state.elapsed, streets: streets)
                let same = expected.advance(tick - expected.elapsed, streets: streets)
                precondition(state == expected && events == same)
                do {
                    let ledger = try VillageLedger(directory: root)
                    try ledger.commit(state, events: events)
                    try ledger.commit(state, events: events)
                }
                guard let saved = try VillageLedger(directory: root).restore(), saved == state else {
                    throw Failure.restore
                }
                state = saved
            }
        }
        var object = try JSONSerialization.jsonObject(with: JSONEncoder().encode(state)) as! [String: Any]
        var town = object["neighbourhood"] as! [String: Any]
        town["revision"] = 0
        object["neighbourhood"] = town
        try rewrite(root, object: object)
        do {
            _ = try VillageLedger(directory: root).restore()
            preconditionFailure("A stale market could run the same day twice")
        } catch VillageLedger.Failure.invalid {}
    }

    private static func damagedOrders(_ root: URL) throws {
        let state = VillageState(seed: 71, streets: streets)
        try VillageLedger(directory: root).commit(state, events: [])
        let initial = try JSONSerialization.jsonObject(with: JSONEncoder().encode(state)) as! [String: Any]
        func reject(_ edit: (inout [String: Any]) -> Void) throws {
            var value = initial
            var town = initial["neighbourhood"] as! [String: Any]
            edit(&town)
            value["neighbourhood"] = town
            try rewrite(root, object: value)
            do {
                _ = try VillageLedger(directory: root).restore()
                preconditionFailure("Damaged reservation accepted")
            } catch VillageLedger.Failure.invalid {}
        }
        try reject { $0["openingBatches"] = 2 }
        try reject { $0["district"] = 8 }
        try reject {
            var bookings = $0["bookings"] as! [[String: Any]]
            bookings.append(bookings[0])
            $0["bookings"] = bookings
        }
        try reject {
            var market = $0["market"] as! [String: Any]
            var homes = market["homes"] as! [String: Any]
            var purses = homes["purses"] as! [Int]
            purses[0] += 1
            homes["purses"] = purses
            market["homes"] = homes
            $0["market"] = market
        }
        // Four flour sacks fit the bin now but not after the promised two arrive.
        try reject {
            var market = $0["market"] as! [String: Any]
            market["flour"] = 4
            $0["market"] = market
        }
        print("Invalid batch count, route, double booking, minted coin and overbooked bin rejected")
    }

    static func recovery() throws {
        try withScratch(migration)
        try withScratch(damagedOrders)
        try withScratch(boundaries)
        print("Stage 05 migration, all 24 midpoint restarts, duplicate commits and stale revision rejection passed")
    }
}
