import Foundation

extension SeasonLifeTests {
    typealias Object = [String: Any]

    static func editingVillage(_ state: VillageState, edit: (inout Object) -> Void) throws -> VillageState {
        var village = try JSONSerialization.jsonObject(with: JSONEncoder().encode(state)) as! Object
        edit(&village)
        return try JSONDecoder().decode(VillageState.self, from: JSONSerialization.data(withJSONObject: village))
    }

    static func editingTown(_ state: VillageState, edit: (inout Object) -> Void) throws -> VillageState {
        try editingVillage(state) { village in
            var town = village["neighbourhood"] as! Object
            edit(&town)
            village["neighbourhood"] = town
        }
    }

    static func legacyBooking() throws {
        // A real pre-season snapshot may contain a late post carrier. Honour
        // the existing order, and require quiet at the next booking.
        let midnight = 18 * hour
        for seed in 1...64 {
            var state = VillageState(seed: UInt64(seed), streets: streets)
            state.advance(midnight - 2 * hour + half - 1, streets: streets)
            let town = state.neighbourhood
            let legacy = DailyRounds.calls(state.date, seed: state.seed, market: town.market,
                                            friends: town.friends, society: town.society, season: nil)
            guard legacy == [.home(.post)] else { continue }
            let booking = Booking(call: .home(.post), waiting: false, friendly: false)
            let entries = try JSONSerialization.jsonObject(with: JSONEncoder().encode([booking]))
            var restored = try editingVillage(state) { village in
                var town = village["neighbourhood"] as! Object
                town.removeValue(forKey: "seasons")
                town["bookings"] = entries
                village["neighbourhood"] = town
                // Before overnight pauses, a new delivery could start
                // even at 22:29. Its basket must still reach the forge.
                var job = village["job"] as! Object
                job.removeValue(forKey: "overnight")
                village["job"] = job
                village["phase"] = 0
            }
            precondition(restored.valid && restored.neighbourhood.seasonalRecords.isEmpty)
            let round = restored.round, start = restored.elapsed, plan = restored.schedule
            var direct = restored
            restored.advance(1, streets: streets)
            precondition(restored.valid && restored.shift(.post)?.task == .home)
            var receipts = restored.advance(half, streets: streets)
            precondition(restored.valid && restored.neighbourhood.bookings.isEmpty)
            precondition(restored.neighbourhood.seasonalRecords.last?.harvest == 0)
            restored = try JSONDecoder().decode(VillageState.self, from: JSONEncoder().encode(restored))
            receipts += restored.advance(plan.end - restored.phase, streets: streets)
            precondition(receipts == direct.advance(plan.end, streets: streets) && direct == restored)
            precondition(receipts == [Receipt(round: round, event: .offered, tick: start + plan.offer),
                                      Receipt(round: round, event: .received, tick: start + plan.take),
                                      Receipt(round: round, event: .packed, tick: start + plan.refill)])
            precondition(restored.valid && restored.job.overnight != nil)
            precondition(!restored.neighbourhood.society.memories.events.contains {
                $0.mark / 16 == start + plan.take && $0.owner == .apprentice && $0.other == .smith
            })
            return
        }
        preconditionFailure("No late legacy round")
    }

    /// Exercise a date when removing a pupil changes the *adult* guest
    /// at the same ranked slot. Both confirmations must survive dinner.
    static func legacyVisit() throws {
        var state = VillageState(seed: 8, streets: streets)
        state.setPace(.generations)
        state.advance(12 * hour + half, streets: streets)
        for _ in 0..<512 {
            let request = TeaRequest(state)!
            let old = state.lineage.eveningVisits(on: state.date.day, legacySlot: true)
            guard let slot = request.visits.indices.first(where: {
                old.indices.contains($0) && old[$0].guest != request.visits[$0].guest
                    && state.lineage.person(old[$0].guest)?.stage(on: state.lineage.day).grown == true
            }) else {
                state.advance(24 * hour, streets: streets)
                continue
            }
            let answer = request.invitation(label: 0, visit: slot)!
            precondition(answer.visitList == .adults)
            state.record(answer)
            var prior = try editingTown(state) { town in
                town.removeValue(forKey: "seasons")
                var history = town["history"] as! Object
                var invite = history["invitation"] as! Object
                invite.removeValue(forKey: "visitList")
                history["invitation"] = invite
                town["history"] = history
            }
            precondition(state.valid && prior.valid)
            state.advance(hour + half, streets: streets)
            prior.advance(hour + half, streets: streets)
            precondition(state.valid && prior.valid)
            precondition(state.life.appointment?.cast.contains(request.visits[slot].guest) == true)
            precondition(prior.life.appointment?.cast.contains(old[slot].guest) == true)
            print("Preserved a pending Stage 08 guest on watched day", state.date.day)
            return
        }
        preconditionFailure("No differing evening appointment found")
    }

    static func memoryPair() throws {
        var remembered = VillageState(seed: 1, streets: streets)
        remembered.setPace(.generations)
        while remembered.season != .winter { remembered.advance(hour, streets: streets) }
        remembered.advance(20 * hour - 1, streets: streets)
        let lesson = remembered.neighbourhood.society.memories.known(to: .baker).first { $0.kind == .taught }!
        precondition(lesson.day == remembered.date.day - 1)
        // Change one eyewitness account only. Keep the pupil's account,
        // friendship, seed, dinner, private calendar and invitation intact.
        var forgotten = try editingTown(remembered) { town in
            var history = town["history"] as! Object
            var memories = history["memories"] as! Object
            let records = memories["events"] as! [Object]
            let kept = records.filter {
                $0["i"] as? Int != lesson.mark || $0["p"] as? Int != Person.baker.rawValue
            }
            precondition(kept.count + 1 == records.count)
            memories["events"] = kept
            history["memories"] = memories
            town["history"] = history
        }
        precondition(remembered.valid && forgotten.valid)
        remembered.advance(1, streets: streets)
        forgotten.advance(1, streets: streets)
        precondition(remembered.neighbourhood.bookings.contains { $0.call == .giftLoaf && !$0.waiting })
        precondition(!forgotten.neighbourhood.bookings.contains { $0.call == .giftLoaf })
        remembered.advance(half, streets: streets)
        forgotten.advance(half, streets: streets)
        let helped = remembered.neighbourhood.market, alone = forgotten.neighbourhood.market
        precondition(remembered.valid && forgotten.valid && helped.loaves == alone.loaves - 1)
        precondition(helped.homes.portions(.cottage) == alone.homes.portions(.cottage) + 1)
        precondition(Household.allCases.allSatisfy { helped.homes.coins($0) == alone.homes.coins($0) })
        print("Winter lesson comparison, cottage portions with memory", helped.homes.portions(.cottage),
              "without", alone.homes.portions(.cottage), "at watched day", remembered.date.day)
    }

    static func recordIntegrity() throws {
        var state = VillageState(seed: 71, streets: streets)
        state.advance(half, streets: streets)
        for (field, value) in [("fish", -1), ("quarter", Int.max), ("harvest", 2), ("imports", 3)] {
            let invalid = try editingTown(state) { town in
                var book = town["seasons"] as! Object
                var records = book["records"] as! [Object]
                records[0][field] = value
                book["records"] = records
                town["seasons"] = book
            }
            precondition(!invalid.valid)
        }
    }
}
