import Foundation

/// Use the same 30-second appointments as the native hosts. No fixture can
/// advance the cart, add a pin or credit a purse independently of its town.
@main enum SupplyTests {
    static let streets = District(StreetPanel.allCases)
    static let hour = NeighbourShift.duration
    static let half = NeighbourShift.midpoint

    static func check(_ result: Bool, _ detail: String = "", line: Int = #line) {
        guard result else {
            FileHandle.standardError.write(Data("Supply check failed at line \(line) \(detail)\n".utf8))
            exit(1)
        }
    }

    static func main() throws {
        firstOrder()
        scarceIron()
        try checkpoint()
        try upgrade()
        try damage()
        try seasons()
    }

    static func firstOrder() {
        var state = VillageState(seed: 71, streets: streets)
        check(state.valid && state.neighbourhood.trade?.sacks == 2)
        let run = state.neighbourhood.cartRun
        check(run?.action == .haul && run?.load == .flour && run?.quantity == 2)
        state.advance(half, streets: streets)
        check(state.neighbourhood.market.flour == 3 && state.neighbourhood.trade?.sacks == 0)
        state.advance(4 * hour - half, streets: streets)
        let before = state.neighbourhood
        check(before.cartRun?.action == .breakdown && before.cartRun?.load == .grain)
        check(before.trade?.field == 3 && before.trade?.grain == 1 && before.trade?.wear == 1)
        state.advance(hour, streets: streets)
        let missed = state.neighbourhood
        check(missed.cartRun?.action == .forge && missed.trade?.broken == true)
        check(missed.bookings.contains { $0.call == .fruitCart && $0.waiting })
        let purse = missed.market.homes.coins(.orchard)
        check(missed.market.iron == 1 && missed.trade?.pins == 0)
        state.advance(half, streets: streets)
        let forged = state.neighbourhood
        check(forged.market.iron == 0 && forged.trade?.pins == 1)
        check(forged.market.homes.coins(.orchard) == purse && forged.fruit == missed.fruit)
        check(forged.market.shortages == missed.market.shortages + 1)
        state.advance(hour, streets: streets)
        let fitted = state.neighbourhood
        check(fitted.cartRun?.action == .fit && fitted.trade?.pins == 0 && fitted.trade?.repairs == 1)
        check(fitted.trade?.wear == 0 && fitted.trade?.field == 3)
        check(state.onDuty(.carpenter) != nil)
        state.advance(hour, streets: streets)
        let resumed = state.neighbourhood
        check(resumed.cartRun?.action == .resume && resumed.cartRun?.load == .grain)
        check(resumed.trade?.grain == 3 && resumed.trade?.field == 1)
        let chain = resumed.trade!.facts.filter { $0.repair == 1 }
        check(chain.map(\.kind) == [.breakdown, .delayed, .forged, .fitted, .resumed])
        check(chain.allSatisfy { $0.street == before.cartRun?.street })
        state.advance(hour, streets: streets)
        let milled = state.neighbourhood
        check(milled.production?.kind == .mill && milled.trade?.grain == 1 && milled.trade?.sacks == 4)
        state.advance(2 * hour, streets: streets)
        let repaired = state.neighbourhood
        check(repaired.market.tackle == 2 && repaired.market.iron == 0)
        check(repaired.production?.kind == .mend && repaired.trade?.cloth == 1 && repaired.trade?.linings == 3)
        state.advance(24 * hour - state.elapsed + half, streets: streets)
        check(state.neighbourhood.trade?.sacks == 2 && state.neighbourhood.market.flour == 3 && state.valid)
        print("First stall waited without payment. One pin, two grain, four fresh sacks and a second bakery delivery")
    }

    static func scarceIron() {
        var state = VillageState(seed: 71, streets: streets)
        // An empty forge must still be able to fix the iron cart itself.
        for _ in 0..<(24 * 60) {
            state.advance(hour, streets: streets)
            guard let run = state.neighbourhood.cartRun, run.action == .breakdown,
                  run.load == .iron, state.neighbourhood.market.iron == 0 else { continue }
            let number = state.neighbourhood.trade!.repairs + 1
            state.advance(half, streets: streets)
            for _ in 0..<48 {
                state.advance(hour, streets: streets)
                let trade = state.neighbourhood.trade!
                guard trade.repairID == nil else { continue }
                let facts = trade.facts.filter { $0.repair == number }.map(\.kind)
                check(facts.contains(.missingIron) && facts.contains(.ironArrived))
                check(facts.filter { $0 == .forged }.count == 1 && facts.filter { $0 == .fitted }.count == 1)
                check(facts.last == .resumed && trade.repairs == number && state.valid)
                print("Iron cart repaired across a night with an emergency blank at tick", state.elapsed)
                return
            }
            check(false, "Stalled cart failed to restart")
        }
        check(false, "No iron shipment failure")
    }
}
