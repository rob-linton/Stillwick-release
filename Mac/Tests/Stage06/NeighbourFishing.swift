import Foundation

extension NeighbourTests {
    static func fishing() throws {
        // As in EconomyTests.interruptions, no replacement rod bridges
        // the gap between day five's missed iron cart and the next repair.
        let cases: [(day: Int, hour: Int, call: MarketCall, task: NeighbourTask, trip: FishingTrip?)] = [
            (1, 7, .cast, .work, .landing),
            (1, 9, .landing, .deliver, nil),
            (1, 12, .cast, .work, .landing),
            (1, 16, .repair, .work, nil),
            (1, 18, .bread(.fisher), .shop, nil),
            (2, 5, .work(.fisher), .work, .soundings),
            (5, 16, .repair, .wait, nil),
            (6, 5, .work(.fisher), .work, nil),
            (6, 7, .cast, .wait, nil),
            (6, 9, .landing, .wait, nil),
            (7, 7, .cast, .work, .landing)
        ]
        for bits in 0...7 where bits != District.marketHidden.rawValue {
            let district = District(rawValue: bits)
            var state = VillageState(seed: 10, streets: district)
            for test in cases {
                let start = (24 * (test.day - 1) + test.hour - 6) * hour
                state.advance(start - state.elapsed, streets: district)
                precondition(state.neighbourhood.bookings.contains { $0.call == test.call })
                precondition(state.shift(.fisher)?.task == test.task)
                let bookings = NeighbourPlan(state).bookings
                let anglers = bookings.filter { $0.fishing != nil }
                guard let trip = test.trip else {
                    precondition(anglers.isEmpty)
                    state.advance(half, streets: district)
                    precondition(NeighbourPlan(state).bookings == bookings)
                    precondition(!NeighbourPlan.pages(state, visible: Set(all)).contains(.river))
                    continue
                }
                precondition(anglers.count == 1)
                let angler = anglers[0]
                precondition(angler.person == .fisher && angler.fishing == trip)
                precondition(bookings.filter { $0.site == angler.site || $0.person == .fisher }.count == 1)
                switch (district.contains(.east), district.contains(.west)) {
                case (true, true): precondition(angler.site == (test.hour < 12 ? .fishing : .quay))
                case (true, false): precondition(angler.site == .fishing)
                case (false, true): precondition(angler.site == .quay)
                case (false, false):
                    precondition(angler.site == .bank)
                    if test.hour == 7 {
                        precondition(bookings.first { $0.person == .baker }?.site == .oven)
                        precondition(bookings.first { $0.person == .fruit }?.site == .fruitCart)
                    }
                }
                if test.hour == 12 { precondition(state.neighbourhood.market.tackle == 0) }
                try checkTrip(angler, in: state)
            }
        }
        print("Fishing on all seven street layouts, dawn, broken tackle, repair and resumption passed")
    }

    private static func checkTrip(_ angler: NeighbourPlan.Booking, in initial: VillageState) throws {
        let panel = angler.site.lane.panel
        let district = initial.neighbourhood.district
        let start = initial.elapsed, midpoint = start + half
        var clips = [String]()
        var tick = start
        while tick < start + hour {
            let cue = angler.cue(at: tick)
            precondition(cue.start == tick && cue.end > tick)
            if cue.page == .river {
                precondition(cue.facing == 1)
                let first = cue.frame(at: tick), last = cue.frame(at: cue.end - 1)
                precondition(first.index == 0 && last.index % 48 == 47)
                precondition(first.foot.x == last.foot.x && first.foot.y == last.foot.y)
            } else {
                precondition(cue.page == .road(.fisher))
            }
            clips.append(cue.clip)
            tick = cue.end
        }
        let turnFirst = angler.site == .quay
        precondition(clips == (turnFirst ? ["walk", "turn", "cast", "watch", "haul", "walk", "outside"]
                                         : ["walk", "cast", "watch", "haul", "turn", "walk", "outside"]))
        let haul = angler.cue(at: midpoint)
        precondition(haul.clip == "haul" && haul.start + FishingTrip.strike == midpoint)

        // Restore saved snapshots immediately before, on and after the transfer.
        // A fresh presenter must keep the same bank and never settle twice.
        var uninterrupted = initial
        uninterrupted.advance(hour - 1, streets: district)
        let before = initial.neighbourhood.market
        let landedCount = angler.fishing == .landing ? 1 : 0
        precondition(uninterrupted.neighbourhood.market.catchBox == before.catchBox + landedCount)
        precondition(!NeighbourPlan.pages(initial, visible: [panel]).contains(.river))
        precondition(!NeighbourPlan.pages(uninterrupted, visible: [panel]).contains(.river))
        for offset in [half - 1, half, half + 1] {
            var state = initial
            state.advance(offset, streets: district)
            let data = try JSONEncoder().encode(state)
            var resumed = try JSONDecoder().decode(VillageState.self, from: data)
            precondition(resumed.valid && resumed == state)
            let visit = NeighbourPlan(resumed).bookings.first { $0.person == .fisher }!
            precondition(visit.cue(at: resumed.elapsed) == haul)
            precondition(NeighbourPlan.pages(resumed, visible: [panel]).contains(.river))
            precondition(!NeighbourPlan.pages(resumed, visible: Set(all).subtracting([panel])).contains(.river))
            let market = resumed.neighbourhood.market
            precondition(market.catchBox == before.catchBox + (offset >= half ? landedCount : 0))
            precondition(market.tackle == before.tackle && market.fish == before.fish)
            resumed.advance(hour - 1 - offset, streets: district)
            precondition(resumed == uninterrupted)
        }
    }
}
