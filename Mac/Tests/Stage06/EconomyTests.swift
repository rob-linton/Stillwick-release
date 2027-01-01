import Foundation

@main
struct EconomyTests {
    static let streets: District = [.east, .west]
    static let hour = NeighbourShift.duration
    static let day = 24 * hour
    static let half = NeighbourShift.midpoint

    static func morning() {
        var state = VillageState(seed: 71, streets: streets)
        let initial = state
        precondition(state.date.hour == 6 && state.neighbourhood.flour == 1)
        precondition(state.shift(.merchant)?.partner == .baker && state.shift(.merchant)?.task == .deliver)
        precondition(state.shift(.baker)?.host == true && state.shift(.baker)?.friendly == false)
        let next = state.shift(.post, ahead: hour)
        precondition(state == initial && next?.partner == .fruit)
        state.advance(half, streets: streets)
        let morning = state.neighbourhood
        precondition(morning.flour == 3 && morning.market.imports == 1)
        precondition(morning.market.homes.coins(.cart) == 10 && morning.market.homes.coins(.bakery) == 6)
        precondition(morning.friends.affection(.baker, for: .merchant) > morning.friends.affection(.merchant, for: .baker))
        state.advance(half, streets: streets)
        precondition(state.shift(.post) == next && state.neighbourhood.flour == 3)
        precondition(state.neighbourhood.market.flour == 2 && !state.neighbourhood.letterDelivered)
        state.advance(half, streets: streets)
        precondition(state.neighbourhood.letterDelivered && state.neighbourhood.loaves == 5)
        precondition(state.neighbourhood.flour == 2 && state.neighbourhood.market.trays == 1)
        precondition(state.neighbourhood.market.catchBox == 1 && state.neighbourhood.market.tackle == 1)
        state.advance(hour, streets: streets)
        precondition(state.neighbourhood.market.sales == 1 && state.neighbourhood.fruit == 3)
        state.advance(hour, streets: streets)
        precondition(state.neighbourhood.market.catchBox == 0 && state.neighbourhood.fish == 1)
        state.advance(hour, streets: streets)
        precondition(state.neighbourhood.fish == 0 && state.neighbourhood.loaves == 3)
        state.advance(6 * hour, streets: streets)
        precondition(state.neighbourhood.market.repairs == 1 && state.neighbourhood.market.tackle == 2)
        state.advance(day - state.elapsed, streets: streets)
        precondition(state.neighbourhood.market.homes.meals == 10 && !state.neighbourhood.letterDelivered)
        precondition(state.shift(.merchant)?.friendly == false)
        state.advance(day, streets: streets)
        precondition(state.shift(.merchant)?.friendly == true)
        print("Reservations, flour, rolls, fishing, smith repairs, meals, post and familiar greetings passed")
    }

    static func schedules() throws {
        var state = VillageState(seed: 903, streets: streets)
        let original = state
        var participants = Set<Neighbour>(), quiet = 0, late = 0, waits = 0, largest = 0, errands = 0
        for _ in 0..<(14 * 24) {
            let before = state
            let now = state.date
            let awake = Neighbour.allCases.filter { state.shift($0) != nil }
            precondition(awake.count <= 4)
            participants.formUnion(awake)
            if (0...3).contains(now.hour) {
                precondition(awake.isEmpty)
                quiet += 1
            }
            if now.hour == 4 || now.hour >= 22 { late += awake.count }
            if state.shift(.child)?.task == .shop { errands += 1 }
            for person in awake {
                let shift = state.shift(person)!
                precondition(shift.start == state.elapsed && shift.end == state.elapsed + hour)
                if shift.task == .wait { waits += 1 }
                if let other = shift.partner {
                    let partner = state.shift(other)!
                    precondition(partner.partner == person && partner.host != shift.host)
                    precondition(partner.start == shift.start && partner.end == shift.end)
                    precondition(partner.friendly == shift.friendly && (partner.task == .wait) == (shift.task == .wait))
                }
            }
            precondition(state.valid)
            state.advance(half, streets: streets)
            precondition(state.valid)
            for person in Neighbour.allCases { precondition(state.shift(person) == before.shift(person)) }
            let bytes = try JSONEncoder().encode(state)
            largest = max(largest, bytes.count)
            state = try JSONDecoder().decode(VillageState.self, from: bytes)
            state.advance(half, streets: streets)
        }
        var direct = original
        direct.advance(state.elapsed, streets: streets)
        let market = state.neighbourhood.market
        precondition(state == direct && state.valid && participants.count == 8 && largest < VillageState.byteLimit)
        precondition(quiet == 56 && late == 0 && waits > 0 && market.shortages > 0)
        precondition(market.repairs > 10 && market.imports > 14 && market.letters == 28 && market.sales > 80)
        precondition(errands > 0 && market.homes.meals == 140 && market.homes.missed == 0)
        print("Fourteen days, eight neighbours, matched calls, quiet hours, supply delays and replay passed,", largest,
              "bytes at peak")
    }

    static func interruptions() {
        // This fisher has no replacement rod when the iron cart misses
        // day five. A completed tackle order can otherwise bridge the gap.
        var state = VillageState(seed: 10, streets: streets)
        state.advance(day * 4, streets: streets)
        let before = state.neighbourhood.market
        precondition(state.shift(.merchant)?.task == .wait && state.shift(.baker)?.task == .wait)
        state.advance(half, streets: streets)
        let delayed = state.neighbourhood.market
        precondition(delayed.imports == before.imports && delayed.shortages == before.shortages + 1)
        precondition(delayed.homes.coins(.cart) == before.homes.coins(.cart))
        state.advance(8 * hour - half, streets: streets)
        precondition(state.shift(.baker)?.task == .wait)
        state.advance(2 * hour, streets: streets)
        precondition(state.shift(.fisher)?.task == .wait)
        precondition(state.neighbourhood.market.tackle == 0 && state.neighbourhood.market.iron == 0)
        state.advance(17 * hour, streets: streets)
        precondition(state.date.hour == 9 && state.shift(.fisher)?.task == .wait)
        state.advance(7 * hour, streets: streets)
        precondition(state.neighbourhood.market.tackle == 0 && state.neighbourhood.market.repairs == before.repairs)
        state.advance(half, streets: streets)
        precondition(state.neighbourhood.market.tackle == 2)
        precondition(state.neighbourhood.market.repairs == before.repairs + 1)
        state.advance(17 * hour, streets: streets)
        precondition(state.date.hour == 9 && state.neighbourhood.fish == 1)
        print("Missed cart, empty flour bin, broken tackle, repair and next catch passed")
    }

    static func meetings() {
        var records = Friendships()
        records.meet(.fisher, .fruit, day: 1, helped: .fruit)
        let first = records
        records.meet(.fruit, .fisher, day: 1, helped: nil)
        precondition(records == first && !records.friendly(.fruit, .fisher))
        records.meet(.fisher, .fruit, day: 2, helped: .fruit)
        precondition(records.friendly(.fruit, .fisher) && records.affection(.fruit, for: .fisher) == 4)
        records.fade(day: 180)
        precondition(!records.friendly(.fruit, .fisher))
        print("One meeting per pair and date, directed affection and fading ties passed")
    }

    static func routeAndPause() {
        var state = VillageState(seed: 5, streets: .east)
        state.redirect(.west)
        precondition(state.neighbourhood.district == .west)
        state.advance(half - 1, streets: .west)
        var agent = VillageAgent(state, streets: .west)
        agent.start(5, streets: .east)
        agent.update(5, pausing: true)
        precondition(agent.state.neighbourhood == state.neighbourhood)
        agent.start(604805, streets: .east)
        agent.update(604805.02, pausing: true)
        precondition(agent.state.neighbourhood.market.imports == 1 && agent.state.neighbourhood.district == .west)
        state = agent.state
        state.advance(hour - state.elapsed, streets: .east)
        precondition(state.neighbourhood.district == .east && state.neighbourhood.market.imports == 1)
        print("Pinned crossing, pause before settlement, week away and next street selection passed")
    }

    static func main() throws {
        morning()
        try schedules()
        interruptions()
        meetings()
        routeAndPause()
        try recovery()
    }
}
