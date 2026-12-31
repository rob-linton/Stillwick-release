extension HouseholdEconomy {
    func valid(lineage: Lineage, tick: Int, marketMeals meals: Int) -> Bool {
        guard (0...1_000_000_000_000).contains(tick), revision == tick / NeighbourShift.midpoint,
              day == lineage.day, day >= 0, lineage.nextID > 0,
              marketMeals == meals, (0...Self.capital).contains(fund),
              (1...24).contains(accounts.count),
              // At most 48 opening portions, 50 bought and 48 supplied
              // for relief per watched day even in a village of 24.
              (0...48 + 98 * VillageDate(ticks: tick).day).contains(supplied),
              (0...supplied).contains(eaten), (0...eaten).contains(relief),
              (0...supplied).contains(returned), transfers.count <= Self.history else { return false }
        var credits = fund, portions = eaten + returned
        var residents = 0, previous = 0
        // Check both unique membership and canonical order. A different
        // order could change a ration or the division of a joint purse.
        for account in accounts {
            let count = account.members.count
            guard (1...24).contains(count), (0...Self.capital).contains(account.coins),
                  (0...Self.capital).contains(account.income), (0...Self.capital).contains(account.expenses),
                  (0...supplied).contains(account.portions),
                  let first = lineage.people.firstIndex(where: { $0.home == account.home }),
                  first >= previous else { return false }
            var member = 0, suppers = 0
            for person in lineage.people where person.home == account.home {
                guard member < count, account.members[member] == person.id else { return false }
                if person.trade?.eatsAtMarket != true { suppers += 1 }
                member += 1
            }
            guard member == count, suppers == account.suppers else { return false }
            previous = first + 1
            residents += member
            credits += account.coins
            portions += account.portions
        }
        guard residents == lineage.people.count, credits == Self.capital, portions == supplied else { return false }
        var last = 0, date = 0, gift = -1
        for item in transfers {
            guard (last...tick).contains(item.tick), (date...day).contains(item.day),
                  item.tick.isMultiple(of: NeighbourShift.midpoint),
                  (0..<lineage.nextID).contains(item.from), (0..<lineage.nextID).contains(item.to),
                  item.from != item.to, (0...Self.capital).contains(item.coins),
                  (0...supplied).contains(item.portions) else { return false }
            let moment = VillageDate(ticks: item.tick)
            if let sponsor = item.sponsor {
                guard item.kind == .gift, (0..<lineage.nextID).contains(sponsor),
                      sponsor != item.from && sponsor != item.to else { return false }
            }
            switch item.kind {
            case .inheritance:
                guard moment.hour == 0, moment.minute == 0, item.coins + item.portions > 0 else { return false }
            case .support:
                guard moment.hour == 6, moment.minute == 30, item.coins == 1, item.portions == 0 else { return false }
            case .gift:
                guard moment.minute == 30, item.tick > gift, item.coins <= (item.sponsor == nil ? 0 : 1),
                      item.portions == 1 else { return false }
                gift = item.tick
            }
            last = item.tick
            date = item.day
        }
        return true
    }
}
