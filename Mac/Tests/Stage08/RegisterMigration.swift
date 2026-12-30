import Foundation

extension RegisterTests {
    static func migration() throws {
        let url = scratch(UUID())
        defer { try? FileManager.default.removeItem(at: url) }
        var old = VillageState(seed: 71, streets: streets)
        let receipts = old.advance(64_352, streets: streets)
        // A Stage 07 market predates both the family clock and its seasonal
        // totals. Compare every field that existed in the old snapshot.
        var town = try JSONSerialization.jsonObject(with: JSONEncoder().encode(old.neighbourhood)) as! [String: Any]
        town.removeValue(forKey: "seasons")
        town.removeValue(forKey: "trade")
        var history = town["history"] as! [String: Any]
        history.removeValue(forKey: "help")
        town["history"] = history
        let prior = try JSONDecoder().decode(Neighbourhood.self, from: JSONSerialization.data(withJSONObject: town))
        precondition(old.job.overnight == nil && prior.seasonalRecords.isEmpty)
        do {
            let ledger = try VillageLedger(directory: url)
            try ledger.commit(old, events: receipts)
            // Recreate the Stage 07 header and tables while keeping a real
            // in-flight errand, receipts, social memories and bookings.
            try ledger.run("""
                DROP TABLE milestones;
                DROP TABLE people;
                DROP TABLE repair_log;
                UPDATE village SET state=CAST(json_set(
                    json_remove(CAST(state AS TEXT),'$.life','$.neighbourhood.seasons',
                                '$.tradeOpening','$.neighbourhood.trade','$.neighbourhood.history.help'),'$.schema',3
                ) AS BLOB)
                """)
        }
        var state = try VillageLedger(directory: url).restore()!
        precondition(state.valid && state.schema == VillageState.currentSchema && state.village == old.village &&
                     state.elapsed == old.elapsed && state.job == old.job && state.phase == old.phase &&
                     state.goods == old.goods && state.neighbourhood == prior &&
                     state.lineage.day == 0 && state.lineage.lastEvent == 0 && state.familyScene.isEmpty)
        let events = state.advance(day, streets: streets)
        precondition(state.neighbourhood.seasonalRecords.count == 1)
        try VillageLedger(directory: url).commit(state, events: events)
        guard try VillageLedger(directory: url).restore() == state else { throw Failure.torn }
        try VillageLedger(directory: url).run("UPDATE people SET birth = birth + 1 WHERE id = 7")
        do {
            _ = try VillageLedger(directory: url).restore()
            throw Failure.damaged
        } catch VillageLedger.Failure.invalid {}
        print("Stage 07 upgrade, unchanged errands and memories, next-day reopening and damaged birth date checks passed")
    }
}
