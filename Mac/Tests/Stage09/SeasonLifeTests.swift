import Foundation

/// Compare the same first year run uninterrupted and one interrupted at
/// every half-hour. Only this test's temporary ledger sees these writes.
@main enum SeasonLifeTests {
    static let streets = District(StreetPanel.allCases)
    static let hour = NeighbourShift.duration
    static let half = NeighbourShift.midpoint

    static func main() throws {
        try firstYear()
        try villageLifeNights()
        try legacyBooking()
        try legacyVisit()
        try memoryPair()
        try recordIntegrity()
        print("Seasonal work, night rest, resource transfers, memory and SQLite recovery passed")
    }

    static func firstYear() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: root) }
        var state = VillageState(seed: 1, streets: streets)
        state.setPace(.generations)
        var direct = state
        var quarters = [state.season], ticks = [Receipt]()
        var days = 0, doublePicking = false, summerCast = false, winterDraw = false, replenished = false
        while state.lineage.day < 360 {
            let before = state
            let clock = before.date
            let calls = before.neighbourhood.bookings
            if clock.hour > 21 || clock.hour < 5 {
                precondition(calls.isEmpty && before.familyScene.isEmpty)
                precondition(before.onDuty(.smith) == nil && before.onDuty(.apprentice) == nil)
            }
            if clock.hour >= 19, let group = before.familyScene.first {
                precondition(group.occasion != .stroll && group.occasion != .work)
                if clock.hour == 20 {
                    precondition(group.people.allSatisfy { $0.stage(on: before.lineage.day).grown })
                }
            }
            if before.season == .winter {
                precondition(!calls.contains { $0.call == .harvest })
                if clock.hour == 5 || clock.hour == 7 { precondition(before.shift(.fisher) == nil) }
            }
            // A crash on either side of the transfer must reproduce the same stock.
            for delta in [half - 1, 1] {
                let receipts = state.advance(delta, streets: streets)
                ticks += receipts
                precondition(state.valid)
                try VillageLedger(directory: root).commit(state, events: receipts)
                let reopened = try VillageLedger(directory: root).restore()!
                precondition(reopened == state)
                state = reopened
            }
            if state.season != before.season { quarters.append(state.season) }
            if clock.hour == 23 && clock.minute == 30 { days += 1 }
            if clock.minute != 0 { continue }
            let prior = before.neighbourhood, after = state.neighbourhood
            let then = prior.seasonalRecords.last!, now = after.seasonalRecords.last!
            let delivered = calls.filter { !$0.waiting }.map(\.call)
            let picked = delivered.contains(.harvest) ? min(8 - prior.fruit, before.season.yield(at: clock.hour)) : 0
            let cart = delivered.contains(.fruitCart) ? min(8 - prior.fruit, 2) : 0
            precondition(now.harvest - then.harvest == picked && now.imports - then.imports == cart)
            precondition(now.fish - then.fish == (delivered.contains(.landing) ? 1 : 0))
            precondition(now.gifts - then.gifts == (delivered.contains(.giftLoaf) ? 1 : 0))
            if before.season == .summer && clock.hour == 5 && delivered.contains(.cast) { summerCast = true }
            if before.season == .autumn && clock.hour == 15 && picked > 0 { doublePicking = true }
            if before.season == .winter && after.fruit < prior.fruit { winterDraw = true }
            if before.season == .winter && cart > 0 { replenished = true }
        }
        precondition(quarters == [.spring, .summer, .autumn, .winter, .spring])
        precondition(summerCast && doublePicking && winterDraw && replenished)
        precondition(state.neighbourhood.seasonalRecords.map(\.season) == Array(quarters.dropFirst()))
        precondition(state.neighbourhood.seasonalRecords.last?.year == 2)
        let receipts = direct.advance(state.elapsed, streets: streets)
        precondition(direct == state && ticks == receipts)
        print("First year", days, "watched dates,", state.elapsed, "ticks,", quarters.map(\.title))
    }
}
