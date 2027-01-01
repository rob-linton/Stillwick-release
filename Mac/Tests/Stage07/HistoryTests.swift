import Foundation

@main
enum HistoryTests {
    private static let streets = District(StreetPanel.allCases)
    private static let hour = NeighbourShift.duration, half = NeighbourShift.midpoint
    private typealias Object = [String: Any]

    static func main() throws {
        retention()
        relationships()
        unavailableGift()
        try week()
        try migration()
        try damage()
        print("Personal memories, week replay, migration and damaged history checks passed")
    }

    /// Scarcity normally prevents an offer. The settlement must also be
    /// harmless if an unavailable order reaches it as a waiting booking.
    private static func unavailableGift() {
        var market = Market(), society = SocialLife()
        let before = market
        precondition(!market.possible(.giftLoaf, day: 1))
        let delayed = Booking(call: .giftLoaf, waiting: true, friendly: true)
        market.settle(delayed)
        society.settle(delayed, at: half, slot: 0)
        precondition(market.loaves == before.loaves && market.homes == before.homes)
        precondition(market.shortages == before.shortages+1)
        let facts = society.memories.events
        precondition(facts.count == 2 && facts.allSatisfy { $0.kind == .disappointed })
    }

    private static func retention() {
        var memories = Recollections()
        memories.share(.baker, .child, .taught, .learned, at: 1, slot: 0)
        let first = memories
        memories.share(.baker, .child, .taught, .learned, at: 1, slot: 0)
        precondition(memories == first && memories.known(to: .tea).isEmpty)
        memories.share(.baker, .child, .taught, .learned, at: 2, slot: 0)
        precondition(memories.events.count == 2 && memories.events.allSatisfy { $0.mark == 32 })
        for other in Person.allCases where other != .baker && other != .child {
            memories.share(.baker, other, .met, .met, at: 3, slot: other.rawValue)
        }
        let kept = memories.known(to: .baker)
        precondition(kept.count == 6 && kept.contains { $0.kind == .taught })
        precondition(memories.valid(at: 3))
        memories.forget(on: 4)
        precondition(memories.known(to: .baker) == kept)
        memories.forget(on: 5)
        precondition(memories.events.count == 2 && memories.known(to: .child).first?.kind == .learned)
        memories.forget(on: 13)
        precondition(memories.events.count == 2)
        memories.forget(on: 14)
        precondition(memories.events.isEmpty)
    }

    private static func relationships() {
        var memories = Recollections()
        func bond(_ a: Person, _ b: Person, _ affection: Int = 8) -> Acquaintance {
            Acquaintance(a, toward: b, memories: memories, affection: affection)
        }
        precondition(!bond(.tea, .post).interest)
        memories.share(.tea, .post, .tea, .tea, at: 1, slot: 0)
        let familiar = bond(.tea, .post)
        precondition(familiar.interest && !bond(.post, .tea, 2).interest)
        memories.share(.child, .tea, .tea, .tea, at: 2, slot: 0)
        precondition(!bond(.child, .tea).interest && !bond(.tea, .child).interest)
        memories.share(.tea, .post, .disappointed, .disappointed, at: 3, slot: 0)
        let wary = bond(.tea, .post)
        precondition(!wary.interest && wary.rivalry > 0 && wary.trust < familiar.trust)
        precondition(wary.rivalry != bond(.post, .tea).rivalry)
        memories.share(.post, .tea, .helped, .received, at: 4, slot: 0)
        precondition(bond(.tea, .post).gratitude == 4 && bond(.post, .tea).gratitude == 0)
        memories.forget(on: 8)
        precondition(bond(.tea, .post).interest && bond(.tea, .post).rivalry == 0)
    }

    /// Interrupt all 168 settlements one tick before, on and after the
    /// transfer. Compare the complete state and workshop receipts with
    /// one uninterrupted advance from the same village.
    private static func week() throws {
        // The current market must schedule a changed errand after a lesson
        // as well as a delayed flour delivery and a gift in this week.
        var state = VillageState(seed: 10, streets: streets)
        var direct = state
        let receipts = direct.advance(7*24*hour, streets: streets)
        var saved = [Receipt]()
        var lessons = 0, gifts = 0, visits = 0, waits = 0, changedErrands = 0
        var lastGift = -1
        for _ in 0..<(7*24) {
            let start = state.elapsed, date = state.date
            saved += state.advance(half-1, streets: streets)
            state = try restored(state)
            let before = state.neighbourhood
            saved += state.advance(1, streets: streets)
            state = try restored(state)
            let after = state.neighbourhood, history = after.society.memories
            precondition(before.bookings == after.bookings && history.valid(at: state.elapsed))
            for (slot, booking) in before.bookings.enumerated() {
                let mark = state.elapsed*16 + slot
                let accounts = history.events.filter { $0.mark == mark }
                func witnesses(_ a: Person, _ b: Person, _ x: Recollection.Kind, _ y: Recollection.Kind) {
                    precondition(accounts.count == 2)
                    precondition(accounts.contains(Recollection(mark: mark, owner: a, other: b, kind: x)))
                    precondition(accounts.contains(Recollection(mark: mark, owner: b, other: a, kind: y)))
                }
                switch booking.call {
                case .watchOven:
                    lessons += 1
                    precondition(before.bookings.contains { $0.call == .bake && !$0.waiting })
                    witnesses(.baker, .child, .taught, .learned)
                    precondition(after.relationship(.child, toward: .baker).mentor)
                    precondition(!after.relationship(.baker, toward: .child).mentor)
                    precondition(after.relationship(.child, toward: .baker).gratitude == 4)
                case .giftLoaf:
                    gifts += 1
                    precondition(!booking.waiting && date.day-lastGift >= 2)
                    lastGift = date.day
                    precondition(before.friends.friendly(.baker, .child))
                    precondition(before.society.memories.known(to: .baker).contains {
                        $0.kind == .taught && $0.day == date.day
                    })
                    witnesses(.baker, .elder, .gave, .gift)
                    precondition(after.relationship(.elder, toward: .baker).gratitude == 6)
                    precondition(before.loaves == before.market.loaves + 1 && after.loaves == before.market.loaves)
                    let homes = before.market.homes, fed = after.market.homes
                    precondition(fed.portions(.cottage) == homes.portions(.cottage)+1)
                    precondition(Household.allCases.allSatisfy { homes.coins($0) == fed.coins($0) })
                    precondition(before.market.sales == after.market.sales)
                case let .visit(guest, .tea):
                    visits += 1
                    precondition(before.society.invitation?.guest == guest)
                    witnesses(Person(guest), .tea, .tea, .tea)
                case .flour where booking.waiting:
                    waits += 1
                    witnesses(.merchant, .baker, .disappointed, .disappointed)
                    precondition(after.relationship(.baker, toward: .merchant).rivalry > 0)
                    precondition(after.market.flour == before.market.flour && after.friends == before.friends)
                case .bake where booking.waiting:
                    precondition(!before.bookings.contains { $0.call == .watchOven })
                    precondition(!history.known(to: .child).contains { $0.kind == .learned && $0.day == date.day })
                case .fruit(.child) where before.market.homes.portions(.cottage) == 3:
                    changedErrands += 1
                    precondition(history.known(to: .child).contains { $0.kind == .learned && $0.day == date.day })
                default: break
                }
            }
            saved += state.advance(1, streets: streets)
            state = try restored(state)
            precondition(state.neighbourhood.society.memories.events.filter { $0.mark/16 == start+half } ==
                         history.events.filter { $0.mark/16 == start+half })
            saved += state.advance(half-1, streets: streets)
        }
        precondition(state.valid && state == direct && saved == receipts)
        precondition(visits == 7 && lessons > 0 && gifts > 0 && waits > 0 && changedErrands > 0)
        let memories = state.neighbourhood.society.memories
        let pickup = receipts.last { $0.event == .received }!
        precondition(memories.known(to: .smith).contains { $0.mark == pickup.tick*16+8 && $0.kind == .received })
        precondition(memories.known(to: .apprentice).contains { $0.mark == pickup.tick*16+8 && $0.kind == .helped })
        print("Week totals, lessons", lessons, "bread gifts", gifts, "tea visits", visits, "flour delays", waits)
    }

    private static func restored(_ state: VillageState) throws -> VillageState {
        let saved = try JSONDecoder().decode(VillageState.self, from: JSONEncoder().encode(state))
        precondition(saved.valid && saved == state)
        return saved
    }

    private static func object(_ state: VillageState) throws -> Object {
        try JSONSerialization.jsonObject(with: JSONEncoder().encode(state)) as! Object
    }

    private static func decode(_ object: Object) throws -> VillageState {
        try JSONDecoder().decode(VillageState.self, from: JSONSerialization.data(withJSONObject: object))
    }

    private static func migration() throws {
        for offset in [half-1, half, half+1] {
            var state = VillageState(seed: 71, streets: streets)
            state.advance(7*hour + offset, streets: streets)
            var old = try object(state), town = old["neighbourhood"] as! Object
            town.removeValue(forKey: "history")
            town.removeValue(forKey: "seasons")
            town.removeValue(forKey: "trade")
            old.removeValue(forKey: "tradeOpening")
            old["neighbourhood"] = town
            old["schema"] = 2
            old.removeValue(forKey: "life")
            var migrated = try decode(old)
            precondition(migrated.valid && migrated.schema == VillageState.currentSchema && migrated.village == state.village)
            precondition(migrated.elapsed == state.elapsed && migrated.job == state.job && migrated.goods == state.goods)
            let local = migrated.neighbourhood
            precondition(local.seasonalRecords.isEmpty)
            precondition(local.market == state.neighbourhood.market && local.friends == state.neighbourhood.friends)
            precondition(local.bookings == state.neighbourhood.bookings && local.society.memories.events.isEmpty)
            precondition(local.society.firstHour == 8 && local.society.invitation == nil)
            migrated.advance(hour-offset+half, streets: streets)
            precondition(migrated.valid && migrated.neighbourhood.relationship(.child, toward: .baker).mentor)
            _ = try restored(migrated)
        }
    }

    private static func damage() throws {
        var state = VillageState(seed: 71, streets: streets)
        state.advance(13*hour + half, streets: streets)
        let source = try object(state)
        let local = source["neighbourhood"] as! Object
        let history = local["history"] as! Object
        let events = (history["memories"] as! Object)["events"] as! [Object]
        var mislabelled = source
        mislabelled["schema"] = 2
        do {
            _ = try decode(mislabelled)
            preconditionFailure("Version change erased a populated history")
        } catch is DecodingError {}
        func reject(_ edited: Object?) throws {
            var town = local, copy = source
            town["history"] = edited
            copy["neighbourhood"] = town
            do {
                let invalid = try decode(copy)
                precondition(!invalid.valid, "Damaged history accepted")
            } catch is DecodingError {}
        }
        func corrupt(_ edit: (inout [Object]) -> Void) throws {
            var altered = events, changed = history
            edit(&altered)
            changed["memories"] = ["events": altered]
            try reject(changed)
        }
        try reject(nil)
        var late = history
        late["firstHour"] = state.elapsed/hour + 2
        try reject(late)
        try corrupt { $0[0]["i"] = (state.elapsed + 1)*16 }
        try corrupt { $0[0]["q"] = $0[0]["p"] }
        try corrupt { $0[0]["k"] = 100 }
        try corrupt { list in
            var conflict = list[0]
            conflict["k"] = Recollection.Kind.stroll.rawValue
            list.append(conflict)
        }
        try corrupt { list in
            var duplicate = list[0]
            duplicate["i"] = 1
            list.append(duplicate)
        }
        try corrupt { list in
            list = (1...7).map { ["p": 0, "q": $0, "k": 0, "i": $0] }
        }
        var altered = history, invite = history["invitation"] as! Object
        invite["evidence"] = [(state.elapsed + 1)*16]
        altered["invitation"] = invite
        try reject(altered)
    }
}
