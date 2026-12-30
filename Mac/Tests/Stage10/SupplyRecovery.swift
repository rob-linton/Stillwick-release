import Foundation

extension SupplyTests {
    typealias Object = [String: Any]

    static func edit(_ state: VillageState, change: (inout Object) -> Void) throws -> VillageState {
        var value = try JSONSerialization.jsonObject(with: JSONEncoder().encode(state)) as! Object
        change(&value)
        return try JSONDecoder().decode(VillageState.self, from: JSONSerialization.data(withJSONObject: value))
    }

    /// Save on either side of the handover. A new store instance and
    /// duplicated commit must agree with an uninterrupted shop.
    static func checkpoint() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        var state = VillageState(seed: 71, streets: streets)
        var direct = state
        for index in 0...11 {
            for offset in [half - 1, half, half + 1] {
                let elapsed = index * hour + offset
                let receipts = state.advance(elapsed - state.elapsed, streets: streets)
                let expected = direct.advance(elapsed - direct.elapsed, streets: streets)
                check(state.valid && receipts == expected && state == direct)
                do {
                    let ledger = try VillageLedger(directory: root)
                    try ledger.commit(state, events: receipts)
                    try ledger.commit(state, events: receipts)
                }
                state = try VillageLedger(directory: root).restore()!
                check(state == direct && state.valid)
            }
        }
        var stall = VillageState(seed: 71, streets: streets)
        stall.advance(4 * hour + half - 1, streets: streets)
        let first = stall.neighbourhood.cartRun!
        var agent = VillageAgent(stall, streets: streets)
        agent.start(5, streets: streets)
        agent.update(5, pausing: true)
        agent.start(604_805, streets: .west)
        check(agent.state == stall)
        agent.update(604_805.02, pausing: true)
        let held = agent.state.neighbourhood
        check(held.cartRun == first && held.trade?.broken == true)
        stall = agent.state
        stall.advance(half, streets: [.west, .marketHidden])
        check(stall.valid && stall.neighbourhood.cartRun?.street == .west)
        print("36 exact SQLite restores, duplicate writes, a week of rest and a vanished cart street passed")
    }

    static func upgrade() throws {
        // Reconstruct a Stage 09 reservation using the identical first
        // flour call. No goods or households are replaced by migration.
        for offset in [0, half - 1, half, half + 1] {
            var current = VillageState(seed: 71, streets: streets)
            current.advance(offset, streets: streets)
            var old = try edit(current) { village in
                village["schema"] = 4
                village.removeValue(forKey: "tradeOpening")
                var town = village["neighbourhood"] as! Object
                town.removeValue(forKey: "trade")
                village["neighbourhood"] = town
            }
            check(old.valid && old.neighbourhood.trade == nil && old.schema == VillageState.currentSchema)
            check(current.neighbourhood.market == old.neighbourhood.market && current.life == old.life)
            let encoded = try JSONEncoder().encode(old)
            old = try JSONDecoder().decode(VillageState.self, from: encoded)
            old.advance(hour - offset, streets: streets)
            current.advance(hour - offset, streets: streets)
            check(old.valid && old.neighbourhood.trade?.facts.isEmpty == true)
            check(old.neighbourhood.market == current.neighbourhood.market && old.goods == current.goods)
        }
        print("Four Stage 09 reservations retained their terms through the first full trading hour")
    }

    static func damage() throws {
        var state = VillageState(seed: 71, streets: streets)
        state.advance(5 * hour, streets: streets)
        func reject(_ body: (inout Object) -> Void) throws {
            let bad = try edit(state) { village in
                var town = village["neighbourhood"] as! Object
                var book = town["trade"] as! Object
                body(&book)
                town["trade"] = book
                village["neighbourhood"] = town
            }
            check(!bad.valid)
        }
        for field in ["grain", "sacks", "field", "plots", "linings", "cloth", "wear", "repairs",
                      "timber", "stallWear", "apronWear"] {
            try reject { $0[field] = Int.max }
        }
        try reject { $0["field"] = 2 }
        try reject { $0["condition"] = "forged" }
        try reject { $0.removeValue(forKey: "failure") }
        try reject { $0.removeValue(forKey: "cart") }
        try reject { book in
            var cart = book["cart"] as! Object
            cart["action"] = "fit"
            book["cart"] = cart
        }
        try reject { book in
            var facts = book["facts"] as! [Object]
            facts[0]["t"] = Int.max
            book["facts"] = facts
        }
        let missing = try edit(state) { village in
            var town = village["neighbourhood"] as! Object
            town.removeValue(forKey: "trade")
            village["neighbourhood"] = town
        }
        check(!missing.valid)
        state.advance(half, streets: streets)
        try reject { book in
            var facts = book["facts"] as! [Object]
            facts.removeLast()
            book["facts"] = facts
        }
        print("Impossible balances, missing ledger, premature fitting, lost load and future journal entry rejected")
    }
}
