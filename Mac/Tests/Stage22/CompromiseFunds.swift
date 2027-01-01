extension CompromiseTests {
    /// Start from the same eligible kit and vary only the trial or the
    /// purse. Check the actual payment path as well as agenda weights.
    static func funds() {
        var village = VillageState(seed: 71, streets: all)
        village.useStage22Policy()
        village.setPace(.generations)
        for _ in 0..<(40 * 48) {
            let before = village
            village.advance(half, streets: all)
            guard let order = village.collective.projects.first(where: { $0.authorised == village.elapsed && $0.repair }),
                  let donor = order.suppliers.first, let index = before.homes.index(donor.id),
                  let last = before.collective.recentOrders.first, let paid = last.authorised,
                  last.reimbursed != true else { continue }
            var trial = VillageCouncil(mode: .compromise)
            trial.simulate(.rotation)
            let plain = trial.priority(order, wear: 3, recent: order.street)
            trial.simulate(.rotation, condition: .emergency)
            precondition(trial.priority(order, wear: 3, recent: order.street) == plain + 64)
            precondition(trial.priority(order, wear: 2, recent: order.street) == plain)
            trial.simulate(.maintenance, condition: .winter)
            for season in VillageSeason.allCases {
                let winter = season == .autumn || season == .winter
                precondition(trial.priority(order, wear: 2, recent: nil, season: season) == (winter ? 24 : 0))
            }
            trial.simulate(.reserve, condition: .winter)
            var sample = CouncilDay(day: VillageDate(ticks: paid).day)
            sample.season = .summer
            trial.history = [sample]
            precondition(trial.reserve(in: [last], season: .winter) == 0)
            trial.history[0].season = .autumn
            precondition(trial.reserve(in: [last], season: .winter) == 1)
            precondition(trial.reserve(in: [last], season: .spring) == 0)
            func orderPaid(_ condition: CouncilCondition?, margin: Int) -> Bool {
                var ledger = before.collective, homes = before.homes, places = before.places
                var council = VillageCouncil(mode: .compromise)
                council.simulate(.rotation, condition: condition)
                homes.accounts[index].coins = homes.accounts[index].need + margin
                let coins = homes.accounts[index].coins
                ledger.open(village.elapsed, life: village.life, town: village.neighbourhood, places: &places,
                            homes: &homes, post: village.post, council: council)
                let paid = ledger.projects.first { $0.id == order.id }!.authorised == village.elapsed
                precondition(homes.accounts[index].coins == coins - (paid ? 1 : 0))
                return paid
            }
            guard orderPaid(nil, margin: 4) else { continue }
            precondition(!orderPaid(.meals, margin: 4))
            precondition(orderPaid(.meals, margin: 5))
            for condition in CouncilCondition.allCases {
                precondition(!orderPaid(condition, margin: 2))
            }
            print("Emergency placement, seasonal priorities and reserve, real payment and four-coin limit passed")
            return
        }
        preconditionFailure("No eligible repair to compare")
    }
}
