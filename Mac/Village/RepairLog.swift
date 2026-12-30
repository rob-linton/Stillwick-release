import Foundation

/// Preserve older linked events outside the small scene shared with the
/// saver. Append in the same transaction as the exact inventory change.
extension VillageLedger {
    func prepareRepairLog() throws {
        try run("""
            CREATE TABLE IF NOT EXISTS repair_log (
                id INTEGER PRIMARY KEY, tick INTEGER NOT NULL, step INTEGER NOT NULL,
                entry BLOB NOT NULL, UNIQUE(tick,step)
            )
            """)
    }

    func saveRepairs(_ state: VillageState, after tick: Int) throws {
        guard let facts = state.neighbourhood.trade?.facts, let latest = facts.last,
              latest.tick > tick else { return }
        var added = false
        for (step, fact) in facts.enumerated() where fact.tick > tick && fact.repair != nil {
            try insert("INSERT INTO repair_log(tick,step,entry) VALUES(\(fact.tick),\(step),?)", entry: fact)
            added = true
        }
        if added {
            try run("DELETE FROM repair_log WHERE id <= (SELECT id FROM repair_log ORDER BY id DESC LIMIT 1 OFFSET 64)")
        }
    }
}
