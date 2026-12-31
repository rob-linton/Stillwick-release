/// Co-operative wages circulate as household credits. The existing market
/// retains its own small float and reserved stock. No new clock or writer.
struct HouseholdEconomy: Codable, Equatable {
    static let capital = 384
    static let history = 12

    var accounts = [HouseAccount]()
    var fund = capital
    var day: Int
    var revision: Int
    var marketMeals: Int
    var supplied = 0, eaten = 0, returned = 0
    var relief = 0
    var transfers = [HouseTransfer]()

    init(lineage: Lineage, tick: Int, marketMeals: Int = 0) {
        day = lineage.day
        revision = tick / NeighbourShift.midpoint
        self.marketMeals = marketMeals
        open(lineage)
        for i in accounts.indices {
            let count = accounts[i].members.count
            // Opening balances only. Never replay a wage or a breakfast
            // that predates the first snapshot of this ledger.
            let purse = min(fund, 4 * count)
            accounts[i].coins = purse
            fund -= purse
            accounts[i].portions = count + accounts[i].suppers
            supplied += accounts[i].portions
        }
    }

    func index(_ person: Int) -> Int? { accounts.firstIndex { $0.members.contains(person) } }
    func account(for person: Int) -> HouseAccount? { index(person).map { accounts[$0] } }

    func canGive(from: Int, to: Int) -> Bool {
        guard let a = account(for: from), let b = account(for: to) else { return false }
        return a.home != b.home && a.spare > 0 && b.room > 0
    }

    /// One public handover per settlement. Duplicate acknowledgements and
    /// stale projections cannot spend a second portion.
    @discardableResult
    mutating func give(from: Int, to: Int, tick: Int, sponsor: Int? = nil, fee: Int = 0) -> Bool {
        guard tick == revision * NeighbourShift.midpoint, !revision.isMultiple(of: 2),
              transfers.last(where: { $0.kind == .gift })?.tick != tick,
              let a = index(from), let b = index(to), a != b,
              accounts[a].spare > 0, accounts[b].room > 0 else { return false }
        if let sponsor {
            guard let payer = index(sponsor), payer != a, payer != b, (0...1).contains(fee),
                  accounts[payer].coins >= fee else { return false }
            accounts[payer].coins -= fee
            accounts[payer].expenses += fee
            accounts[a].coins += fee
            accounts[a].income += fee
        } else if fee != 0 { return false }
        accounts[a].portions -= 1
        accounts[b].portions += 1
        record(.gift, tick: tick, from: from, to: to, coins: fee, portions: 1, sponsor: sponsor)
        return true
    }

    mutating func record(_ kind: HouseTransfer.Kind, tick: Int, from: Int, to: Int,
                         coins: Int = 0, portions: Int = 0, sponsor: Int? = nil) {
        if transfers.count == Self.history { transfers.removeFirst() }
        transfers.append(HouseTransfer(kind: kind, day: day, tick: tick, from: from, to: to,
                                       coins: coins, portions: portions, sponsor: sponsor))
    }

    /// Follow the owner's existing half-hour settlements. A Generations
    /// page turn changes the roster exactly once with no unseen pay days.
    mutating func advance(lineage: Lineage, street: Neighbourhood, tick: Int, smithPresent: Bool = true) {
        guard tick == (revision + 1) * NeighbourShift.midpoint else { return }
        revision += 1
        let date = VillageDate(ticks: tick)
        if revision.isMultiple(of: 2) {
            if date.hour == 0 { move(lineage, tick: tick) }
            return
        }
        if date.hour == 6 {
            payDay(lineage, tick: tick)
            shop(lineage, street: street, date: date)
        }
        payWork(lineage, street: street, smithPresent: smithPresent)
        if date.hour == 7 { breakfast() }
        if date.hour == 19 { supper(meals: street.market.homes.meals) }
    }
}
