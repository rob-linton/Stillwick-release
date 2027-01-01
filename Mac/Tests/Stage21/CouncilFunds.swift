extension CouncilTests {
    /// Exercise competing terms against an actual ready order. Change only
    /// the site wear or purse named by a case. All ledgers are disposable.
    static func funds() {
        var village = VillageState(seed: 71, streets: all)
        village.useStage20Policy()
        village.useStage21Policy()
        village.setPace(.generations)
        for _ in 0..<(60 * 48) {
            let before = village
            village.advance(half, streets: all)
            guard let order = village.collective.projects.first(where: { $0.authorised == village.elapsed && $0.repair }),
                  let payer = order.suppliers.first, let home = before.homes.index(payer.id),
                  let site = before.places.sites.firstIndex(where: { $0.kind == order.kind }),
                  !before.collective.recentOrders.isEmpty, before.homes.fund > 24 else { continue }
            func run(_ policy: CouncilPolicy?, wear: Int, limit: Bool = false) -> (Bool, Bool) {
                var council = VillageCouncil(mode: .governance)
                council.simulate(policy)
                var ledger = before.collective, places = before.places, homes = before.homes
                places.sites[site].wear = wear
                if limit { homes.accounts[home].coins = homes.accounts[home].need + 2 }
                let start = homes
                ledger.open(village.elapsed, life: village.life, town: village.neighbourhood, places: &places,
                            homes: &homes, post: village.post, council: council)
                let result = ledger.projects.first { $0.id == order.id }!
                let refund = result.reimbursed == true
                if refund {
                    precondition(policy == .reserve && wear == 3 && result.authorised == village.elapsed)
                    precondition(homes.accounts[home].coins == start.accounts[home].coins && homes.fund == start.fund)
                }
                if limit { precondition(homes.accounts[home].coins == start.accounts[home].coins) }
                let paid = homes
                ledger.open(village.elapsed, life: village.life, town: village.neighbourhood, places: &places,
                            homes: &homes, post: village.post, council: council)
                if result.authorised != nil { precondition(homes == paid) }
                return (result.authorised != nil, refund)
            }
            guard run(nil, wear: 3).0 && run(.reserve, wear: 3).1 else { continue }
            precondition(!run(.reserve, wear: 2).1)
            for rule in CouncilPolicy.allCases { precondition(!run(rule, wear: 3, limit: true).0) }
            var memory = VillageCouncil(mode: .memory)
            var history = CouncilDay(day: 1)
            history.samples = 48
            history.closedHalfHours = 47
            memory.history = [history]
            precondition(memory.priority(order, wear: 3, recent: nil) == 0)
            memory.history[0].closedHalfHours = 48
            precondition(memory.priority(order, wear: 3, recent: nil) == 6)
            precondition(memory.priority(order, wear: 2, recent: nil) == 0)
            let off = VillageCouncil(mode: .off)
            precondition(off.priority(order, wear: 3, recent: nil) == 0)
            var household = before.homes.accounts[home]
            household.coins = household.need + 3
            var rule = VillageCouncil(mode: .governance)
            rule.simulate(.thrift)
            precondition(!rule.allows(household, recent: [], season: .spring))
            rule.simulate(.winter)
            precondition(!rule.allows(household, recent: [], season: .winter))
            precondition(rule.allows(household, recent: [], season: .summer))
            rule.simulate(.fairness)
            precondition(!rule.allows(household, recent: [order], season: .summer))
            print("Repeat payers, seasonal savings, reserve refunds, duplicate charges and nine meal protections passed")
            return
        }
        preconditionFailure("No qualifying emergency order")
    }
}
