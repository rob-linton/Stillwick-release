/// Experimental utilities for branches from the same decision, all ending
/// after the same supper. Higher scores are better. No forecast is saved.
struct ForecastOutcome {
    private struct Pair: Hashable {
        let a, b: Int
        init(_ bond: LifeBond) { a = bond.a; b = bond.b }
    }

    static func social(_ state: VillageState, since initial: VillageState) -> Double {
        // Two points per emergency portion already supplied, one per
        // breakfast portion still missing before tomorrow's shopping.
        let relief = state.homes.relief - initial.homes.relief
        let gap = state.homes.accounts.reduce(0) { $0 + max(0, $1.members.count - $1.portions) }

        // Stable IDs survive changes of trade. Compare retained pairs only,
        // so a departure cannot erase a lifetime's affinity from the score.
        var previous = [Pair: LifeBond]()
        for bond in initial.lineage.bonds { previous[Pair(bond)] = bond }
        var contacts = 0, gains = 0
        for bond in state.lineage.bonds {
            let old = previous[Pair(bond)]
            if bond.dates > (old?.dates ?? 0) { contacts += 1 }
            let a = max(0, bond.likedByA - (old?.likedByA ?? 0))
            let b = max(0, bond.likedByB - (old?.likedByB ?? 0))
            gains += min(16, a + b)
        }
        // One eighth per distinct pair with a new meeting date, plus
        // at most another eighth for gains across the two directions.
        return Double(contacts) / 8 + Double(gains) / 128 - Double(2 * relief + gap)
    }

    static func food(_ state: VillageState, since initial: VillageState) -> Double {
        // The noon loaf belongs to the market's separate pantries. Charge
        // two points per missed meal, one per portion of reserve grain
        // served and a quarter per unfilled market order.
        let town = state.neighbourhood, before = initial.neighbourhood
        let missed = town.market.homes.missed - before.market.homes.missed
        let reserve = (town.trade?.totals.served ?? 0) - (before.trade?.totals.served ?? 0)
        let waits = town.market.shortages - before.market.shortages
        return -Double(2 * missed + reserve) - Double(waits) / 4
    }
}
