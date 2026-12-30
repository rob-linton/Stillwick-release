import Foundation

@main enum HouseTests {
    static let streets = District(StreetPanel.allCases)
    static let half = NeighbourShift.midpoint

    static func main() throws {
        try opening()
        provisioning()
        try upgrade()
        try generations()
    }

    static func opening() throws {
        var state = VillageState(seed: 71, streets: streets)
        precondition(state.homes.accounts.count == 15)
        precondition(state.homes.account(for: 2)?.members == [0, 2])
        precondition(state.homes.account(for: 6)?.members == [6, 7])
        precondition(state.homes.account(for: 16)?.members == [11, 16])
        state.advance(half, streets: streets)
        let home = state.homes
        precondition(home.account(for: 12)!.income == 3 && home.account(for: 5)!.income == 0)
        precondition(home.account(for: 12)!.expenses > 0)
        state.advance(6 * half, streets: streets)
        let street = state.neighbourhood
        precondition(street.bookings.contains { $0.call == .landing && !$0.waiting })
        precondition(state.homes.account(for: 5)!.income == 2)
        precondition(state.homes.eaten == state.lineage.people.count)
        var copy = state.homes
        let donor = copy.accounts.first { $0.spare > 0 }!
        let guest = copy.accounts.first { $0.need > 0 }!
        let a = donor.members[0], b = guest.members[0], time = state.elapsed
        precondition(!copy.give(from: b, to: a, tick: time))
        precondition(!copy.give(from: a, to: a, tick: time))
        precondition(!copy.give(from: a, to: b, tick: time - 1))
        precondition(copy.canGive(from: a, to: b))
        precondition(copy.give(from: a, to: b, tick: time))
        precondition(copy.account(for: a)?.portions == donor.portions - 1)
        precondition(copy.account(for: b)?.portions == guest.portions + 1)
        let encoded = try JSONEncoder().encode(copy)
        var restored = try JSONDecoder().decode(HouseholdEconomy.self, from: encoded)
        precondition(!restored.give(from: a, to: b, tick: time))
        restored.advance(lineage: state.lineage, street: street, tick: time)
        precondition(copy == restored)
        func valid(_ book: HouseholdEconomy) -> Bool {
            book.valid(lineage: state.lineage, tick: time, marketMeals: street.market.homes.meals)
        }
        precondition(valid(copy))
        func reject(_ change: (inout HouseholdEconomy) -> Void) {
            var broken = copy
            change(&broken)
            precondition(!valid(broken))
        }
        reject { $0.accounts[0].coins += 1 }
        reject { $0.accounts[0].members.append(4) }
        reject { $0.accounts[1].portions = Int.max }
        reject { $0.marketMeals += 1 }
        reject { $0.transfers.append($0.transfers.last!) }
        reject { $0.accounts.swapAt(0, 1) }
        print("Joint purses, a catch paid on landing, one gift across replay and six damaged ledgers passed")
    }

    /// Hold the roster, purses and order of doors fixed. A broken cart
    /// and a winter crossing must both constrain the co-operative order.
    static func provisioning() {
        var state = VillageState(seed: 71, streets: streets)
        let open = state.neighbourhood, homes = state.homes
        state.advance(9 * half, streets: streets)
        precondition(state.neighbourhood.trade?.broken == true)
        func supplied(day: Int, street: Neighbourhood) -> Int {
            var test = homes
            test.day = day
            test.shop(state.lineage, street: street, date: VillageDate(ticks: 0))
            let purchases = test.supplied - homes.supplied
            precondition(test.accounts.reduce(0) { $0 + $1.coins } + test.fund == HouseholdEconomy.capital)
            return purchases
        }
        let spring = supplied(day: 0, street: open)
        precondition(supplied(day: 0, street: state.neighbourhood) == spring - 3)
        precondition(supplied(day: 180, street: open) > spring)
        precondition(supplied(day: 270, street: open) < spring)
    }

    /// Remove only the new ledgers to form a Stage 10 save. Both sides of
    /// supper must neither miss a meal nor count earlier market meals twice.
    static func upgrade() throws {
        for offset in [-1, 0, 1] {
            var state = VillageState(seed: 71, streets: streets)
            let supper = (48 * 4 + 27) * half
            state.advance(supper + offset, streets: streets)
            let data = try JSONEncoder().encode(state)
            var snapshot = try JSONSerialization.jsonObject(with: data) as! [String: Any]
            snapshot["schema"] = 5
            snapshot.removeValue(forKey: "homes")
            snapshot.removeValue(forKey: "stories")
            var upgraded = try JSONDecoder().decode(VillageState.self,
                from: JSONSerialization.data(withJSONObject: snapshot))
            precondition(upgraded.valid && upgraded.neighbourhood == state.neighbourhood)
            precondition(upgraded.homes.eaten == 0 && upgraded.homes.transfers.isEmpty)
            let meals = upgraded.neighbourhood.market.homes.meals
            upgraded.advance(2, streets: streets)
            let delivered = upgraded.neighbourhood.market.homes.meals - meals
            let expected = offset < 0 ? upgraded.lineage.people.count : 0
            precondition(upgraded.valid && delivered + upgraded.homes.eaten == expected)
        }
        print("Three upgrades around supper kept market reservations and counted each new diner once")
    }
}
