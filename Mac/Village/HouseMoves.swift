extension HouseholdEconomy {
    /// The order of residents in Lineage is stable. One pass gathers new
    /// couples, children and their carers under the same roof.
    mutating func open(_ lineage: Lineage) {
        for person in lineage.people {
            let i: Int
            if let existing = accounts.firstIndex(where: { $0.home == person.home }) {
                i = existing
            } else {
                i = accounts.count
                accounts.append(HouseAccount(home: person.home))
            }
            accounts[i].members.append(person.id)
            if person.trade?.eatsAtMarket != true { accounts[i].suppers += 1 }
        }
    }

    mutating func move(_ lineage: Lineage, tick: Int) {
        let old = accounts
        accounts = []
        day = lineage.day
        open(lineage)
        for previous in old {
            for (position, member) in previous.members.enumerated() {
                let coins = previous.share(of: previous.coins, at: position)
                let food = previous.share(of: previous.portions, at: position)
                if let i = index(member) {
                    accounts[i].coins += coins
                    accounts[i].portions += food
                } else if let heir = lineage.events.first(where: {
                    $0.kind == .inheritance && $0.subject == member
                })?.other, let i = index(heir) {
                    // Follow the same heir as the personal keepsakes.
                    accounts[i].coins += coins
                    accounts[i].portions += food
                    if coins + food > 0 {
                        record(.inheritance, tick: tick, from: member, to: heir, coins: coins, portions: food)
                    }
                } else {
                    // A traveller redeems the credits before leaving and
                    // takes their share of the pantry on the road.
                    fund += coins
                    returned += food
                }
            }
        }
        for newcomer in lineage.events where newcomer.kind == .arrival {
            if let i = index(newcomer.subject) { pay(3, to: i) }
        }
    }
}
