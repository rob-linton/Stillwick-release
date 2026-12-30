import Foundation

extension SeasonLifeTests {
    /// Village Life watches every date, so this catches counters that would
    /// only overflow after many visits to the same season in Generations.
    static func villageLifeNights() throws {
        var state = VillageState(seed: 1, streets: streets)
        for (season, cutoff) in [(VillageSeason.spring, 16), (.summer, 17), (.autumn, 16), (.winter, 15)] {
            precondition(state.season == season && state.date.hour == 6)
            let last = state.elapsed + (cutoff - 6) * hour
            precondition(WorkshopHours.atHome(from: last - 1, season: season) == nil)
            precondition(WorkshopHours.atHome(from: last, season: season) == (30 - cutoff) * hour)
            try overnight(in: state)
            for _ in 0..<90 {
                let receipts = state.advance(24 * hour, streets: streets)
                precondition(state.valid && receipts.allSatisfy { (6...21).contains(VillageDate(ticks: $0.tick).hour) })
            }
            let record = state.neighbourhood.seasonalRecords.dropLast().last!
            precondition(record.season == season)
            if season == .winter { precondition(record.harvest == 0 && record.imports > 0 && record.fish <= 90) }
            else { precondition(record.harvest > 0 && record.fish > 90) }
        }
        precondition(state.lineage.day == 360 && state.neighbourhood.market.homes.missed == 0)
        print("Four dispatch cutoffs, 360 watched days and", state.neighbourhood.market.homes.meals,
              "meals with no missed suppers or new overnight receipts")
    }

    private static func overnight(in morning: VillageState) throws {
        var state = morning
        state.advance(16 * hour, streets: streets)
        let start = state.elapsed, goods = state.goods, sales = state.neighbourhood.market.sales
        let wait = state.job.overnight!
        precondition(state.date.hour == 22 && wait - state.phase == 8 * hour)
        var direct = state
        // Disconnect both external displays while the workshop is shut.
        // Route choice can change, the opening time and tray cannot.
        var redirected = state
        let market = District([.market])
        redirected.redirect(market)
        precondition(redirected.valid && redirected.job.overnight == wait && redirected.job.visit == .market)
        precondition(redirected.advance(8 * hour, streets: market).isEmpty)
        precondition(redirected.valid && redirected.goods == goods && redirected.phase == wait)
        precondition(redirected.neighbourhood.district == market && redirected.onDuty(.smith) != nil)

        let altered = try editingVillage(state) { village in
            var job = village["job"] as! Object
            job["overnight"] = wait - 1
            village["job"] = job
        }
        precondition(!altered.valid)

        for offset in [0, hour, 2 * hour, 6 * hour, 7 * hour - 1, 7 * hour, 8 * hour - 1, 8 * hour] {
            let receipts = state.advance(start + offset - state.elapsed, streets: streets)
            precondition(receipts.isEmpty && state.goods == goods && state.neighbourhood.market.sales == sales)
            precondition(state.valid)
            if offset < 7 * hour {
                precondition(state.familyScene.isEmpty && state.neighbourhood.bookings.isEmpty)
                precondition(Neighbour.allCases.allSatisfy { state.shift($0) == nil })
            } else {
                precondition(state.shift(.baker) != nil || state.date.hour == 6)
            }
            if offset < 8 * hour {
                precondition(state.onDuty(.smith) == nil && state.onDuty(.apprentice) == nil)
                precondition(Workshop.action(state).clip == "vacant")
            }
            state = try JSONDecoder().decode(VillageState.self, from: JSONEncoder().encode(state))
        }
        precondition(state.phase == wait && state.date.hour == 6)
        precondition(state.onDuty(.smith) != nil && state.onDuty(.apprentice) != nil)
        precondition(Workshop.action(state).start == wait && Workshop.action(state).clip != "vacant")

        let plan = state.schedule
        var receipts = [Receipt]()
        for tick in [plan.offer, plan.take, plan.refill] {
            precondition(state.advance(tick - state.phase - 1, streets: streets).isEmpty)
            state = try JSONDecoder().decode(VillageState.self, from: JSONEncoder().encode(state))
            receipts += state.advance(1, streets: streets)
            precondition(state.valid)
        }
        precondition(receipts.map(\.event) == [.offered, .received, .packed])
        precondition(receipts == direct.advance(state.elapsed - start, streets: streets) && state == direct)
    }
}
