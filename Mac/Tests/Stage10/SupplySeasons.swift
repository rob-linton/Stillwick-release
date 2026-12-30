import Foundation

extension SupplyTests {
    /// Every eligible layout sees the same economy. Sample the actual
    /// clock on both sides of each transfer, including the silent hours.
    static func seasons() throws {
        var streetsSeen = Set<Visit>(), shifts = Set<ProductionShift.Kind>()
        var loads = Set<CartRun.Load>(), wear = Set<Int>()
        var suppliers = 0, meals = 0, largest = 0, repairs = 0, days = 0
        var boards = 0, aprons = 0, helped = 0
        for mask in 0...7 where mask != District.marketHidden.rawValue {
            let district = District(rawValue: mask)
            var state = VillageState(seed: UInt64(mask + 1), streets: district)
            if mask.isMultiple(of: 2) { state.setPace(.generations) }
            var expected = state
            for _ in 0..<(24 * 52) {
                let town = state.neighbourhood, street = town.cartRun, shift = town.production
                let detail = "mask \(mask), tick \(state.elapsed)"
                if state.date.hour > 21 || state.date.hour < 5 {
                    check(shift == nil && street == nil, detail)
                }
                if let street {
                    check(district.visible.contains(street.street), detail)
                    if street.action == .haul || street.action == .resume {
                        loads.insert(street.load)
                        streetsSeen.insert(street.street)
                    }
                    if street.action == .fit { check(state.onDuty(.carpenter) != nil, detail) }
                    if street.action == .forge { check(state.onDuty(.smith) != nil, detail) }
                }
                if let shift {
                    shifts.insert(shift.kind)
                    check(district.visible.contains(shift.street), detail)
                    check(state.life.appointment?.cast.contains(shift.worker) != true, detail)
                    check(state.season != .winter || (shift.kind != .sow && shift.kind != .harvest), detail)
                    if shift.kind == .wedding {
                        check(state.lineage.events.contains { $0.kind == .wedding }, detail)
                    }
                }
                check(state.valid, detail)
                state.advance(half, streets: district)
                let current = state.neighbourhood, trade = current.trade!
                check(state.valid && street == current.cartRun && shift == current.production, detail)
                check(trade.facts.count <= TradeBook.history, detail)
                let before = town.trade!
                if shift?.kind == .stall {
                    check(before.stallWear >= TradeBook.boardLife && before.timber == 1)
                    check(street?.action != .fit && state.onDuty(.carpenter)?.id == shift?.worker)
                    check(trade.timber == 0)
                    if district.visible.contains(.market) { check(shift?.street == .market) }
                    boards += 1
                }
                if shift?.kind == .clothes {
                    check(before.apronWear >= TradeBook.apronLife && before.cloth == trade.cloth + 1)
                    check(trade.apronWear == before.apronWear - TradeBook.apronLife)
                    aprons += 1
                }
                if trade.timber > before.timber {
                    check(street?.action == .haul || street?.action == .resume)
                }
                for booking in town.bookings where !booking.waiting {
                    if case let .provision(person) = booking.call {
                        check(trade.facts.contains {
                            $0.tick == state.elapsed && $0.kind == .shared && $0.recipient == person
                        })
                        helped += 1
                    }
                }
                if let broken = trade.failure {
                    check(state.elapsed - broken.start < 48 * hour, "Stranded cart \(detail)")
                }
                if state.date.hour == 16 {
                    let bytes = try JSONEncoder().encode(state)
                    largest = max(largest, bytes.count)
                    state = try JSONDecoder().decode(VillageState.self, from: bytes)
                    wear.insert(trade.limit)
                    days += 1
                }
                state.advance(half, streets: district)
            }
            expected.advance(state.elapsed, streets: district)
            check(expected == state && state.valid)
            let market = state.neighbourhood.market, trade = state.neighbourhood.trade!
            check(market.homes.missed == 0 && trade.repairs > 0)
            check(trade.totals.grown > 0 && trade.totals.flour > 0 && trade.totals.patched > 0)
            suppliers += trade.totals.flour
            meals += market.homes.meals
            repairs += trade.repairs
        }
        check(shifts == [.sow, .harvest, .mill, .mend, .wedding, .clothes, .stall])
        check(boards > 0 && aprons > 0 && helped > 0)
        print(boards, "stall boards replaced,", aprons, "aprons mended,", helped, "loaves shared by rule")
        check(streetsSeen == [.west, .east, .market] && loads == [.flour, .iron, .fruit, .grain])
        check(wear.count >= 4 && largest < VillageState.byteLimit)
        print(days, "watched dates on seven layouts, both calendars,", repairs, "fittings,",
              suppliers, "flour sacks,", meals, "suppers, largest sampled save", largest)
    }
}
