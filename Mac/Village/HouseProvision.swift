extension HouseholdEconomy {
    /// A separate co-operative order for dry provisions. Seasonal capacity
    /// and a stranded cart limit the boat's delivery. Pay for what arrives.
    mutating func shop(_ lineage: Lineage, street: Neighbourhood, date: VillageDate) {
        let season = VillageSeason(day: day)
        let population = lineage.people.count
        let extra: Int
        switch season {
        case .spring: extra = 1
        case .summer: extra = 3
        case .autumn: extra = population / 2
        case .winter: extra = -population / 4
        }
        let supper = accounts.reduce(0) { $0 + $1.suppers }
        var supply = population + supper + extra - (street.trade?.broken == true ? 3 : 0)
        // Everyone has a first turn for today's needs before the second
        // round for tomorrow. Rotate the first doorstep on watched days.
        for reserves in [false, true] {
            for offset in accounts.indices {
                let i = (date.day + offset) % accounts.count
                let count = accounts[i].members.count
                if !reserves && season == .winter && accounts[i].coins > accounts[i].need {
                    spend(1, at: i) // winter fuel
                }
                let target = count + accounts[i].suppers + (reserves ? count + 1 : 0)
                let order = min(supply, accounts[i].coins, max(0, target - accounts[i].portions))
                if order > 0 {
                    spend(order, at: i)
                    accounts[i].portions += order
                    supply -= order
                    supplied += order
                }
            }
        }
    }

    mutating func breakfast() {
        for i in accounts.indices { serve(accounts[i].members.count, at: i) }
    }

    mutating func supper(meals: Int) {
        // Attribute only actual new market meals. An old village can
        // arrive part-way through a day with thousands already booked.
        var places = meals - marketMeals
        marketMeals = meals
        for i in accounts.indices {
            let count = accounts[i].members.count
            let paid = min(places, count - accounts[i].suppers)
            places -= paid
            serve(count - paid, at: i)
        }
    }

    private mutating func serve(_ count: Int, at i: Int) {
        // A small emergency order keeps a child or an elder fed when
        // a family could neither buy nor borrow the last portion.
        let short = max(0, count - accounts[i].portions)
        supplied += short
        relief += short
        accounts[i].portions -= count - short
        eaten += count
    }
}
