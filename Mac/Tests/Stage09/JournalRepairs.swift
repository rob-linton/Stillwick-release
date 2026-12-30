import Foundation

extension JournalTests {
    /// Compare the journal before and after commits, including the point
    /// where the first repair disappears from both bounded histories.
    static func checkRepairs() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let panels = District([.market, .east])
        var state = VillageState(seed: 71, streets: panels)
        state.setPace(.generations)
        try VillageLedger(directory: folder).commit(state, events: [])
        let store = try VillageStore(support: folder)
        let first = try store.restore(streets: panels)
        precondition(first == state)
        var receipts = state.advance(9_900, streets: panels)
        let request = HelpRequest(state)!
        let index = HelpFeatures.rank(request.plan.options.map(\.features))!
        state.record(request.plan.choice(at: index)!)
        receipts += state.advance(3_600, streets: panels)
        let initialReceipts = receipts
        let firstRun = JournalBook(state, archive: store.archive)
        precondition(firstRun.repairs.map(\.kind) == [.breakdown, .delayed, .forged, .shared, .fitted, .resumed])
        precondition(firstRun.repairs.allSatisfy { $0.repair == 1 })
        precondition(firstRun.repairs.first { $0.kind == .shared }?.recipient == .post)
        if CommandLine.arguments.count == 3 { try preview(book: firstRun, prefix: "DayOne") }
        var expected = [TradeFact]()
        var through = 0
        for _ in 0..<160 {
            let facts = state.neighbourhood.trade!.facts
            expected += facts.filter { $0.repair != nil && $0.tick > through }
            through = state.elapsed
            let pending = JournalTrade.repairs(state, archive: store.archive)
            precondition(pending == Array(expected.suffix(64)))
            for _ in 0..<2 {
                store.save(state, receipts) { preconditionFailure("Repair save failed") }
            }
            store.flush()
            let saved = JournalTrade.repairs(state, archive: store.archive)
            precondition(saved == pending)
            if expected.count > 74 { break }
            receipts = state.advance(day/2, streets: panels)
        }
        precondition(expected.count > 74 && expected.suffix(64).first!.repair != 1)
        let reloaded = try store.restore(streets: panels)
        precondition(reloaded == state && state.neighbourhood.trade!.facts.count == 36)
        precondition(JournalBook(reloaded, archive: store.archive).repairs == Array(expected.suffix(64)))
        let other = VillageState(seed: 71, streets: panels)
        precondition(JournalTrade.repairs(other, archive: store.archive).isEmpty)
        // A missing step at the same tick as a surviving step must not
        // obscure the delivered loaf. Damage only a private test register.
        let damaged = folder.appendingPathComponent("Damaged")
        let sample = firstRun.state
        let missing = sample.neighbourhood.trade!.facts.first { $0.kind == .shared }!
        do {
            let ledger = try VillageLedger(directory: damaged)
            try ledger.commit(sample, events: initialReceipts)
            try ledger.run("DELETE FROM repair_log WHERE id = (SELECT min(id) FROM repair_log WHERE tick = \(missing.tick))")
        }
        let alternate = try VillageStore(support: damaged)
        let repaired = try alternate.restore(streets: panels)
        precondition(JournalTrade.repairs(repaired, archive: alternate.archive) == firstRun.repairs)
        print("Repair journal ordered and bounded across pending, duplicate and restored saves,", expected.count, "entries")
    }
}
