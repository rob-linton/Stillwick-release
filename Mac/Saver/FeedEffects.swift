extension FeedChange {
    /// Compare the booking with its settlement. A fresh launch or a missed
    /// revision has no reliable baseline for a numerical change.
    static func effect(_ state: VillageState, since prior: VillageState?, at tick: Int) -> FeedChange? {
        let town = state.neighbourhood, date = VillageDate(ticks: tick)
        guard let prior, prior.village == state.village, prior.elapsed < tick, tick <= state.elapsed,
              prior.neighbourhood.revision + 1 == town.revision,
              town.revision * NeighbourShift.midpoint == tick, date.minute == 30 else { return nil }
        let before = prior.lineage, after = state.lineage
        func result(_ text: String) -> FeedChange { FeedChange(tick, .effect, text) }

        func relationship(_ a: Villager, _ b: Villager, afterMeeting: String) -> FeedChange? {
            for (person, other) in [(a, b), (b, a)] {
                let old = before.affinity(person.id, toward: other.id)
                let new = after.affinity(person.id, toward: other.id)
                if new > old {
                    return result("\(afterMeeting), \(person.name)’s affinity for \(other.name) rose from \(old) to \(new).")
                }
            }
            // Affinity can reach its ceiling while the pair keep meeting.
            let old = before.bond(a.id, b.id)?.dates ?? 0
            guard let new = after.bond(a.id, b.id)?.dates, new > old else { return nil }
            return result("\(a.name) and \(b.name) have met on \(new) different days, up from \(old).")
        }

        func meal(_ giver: Villager, _ recipient: Villager, from old: Int, to new: Int) -> FeedChange? {
            guard new == old + 1 else { return nil }
            let unit = new == 1 ? "portion" : "portions"
            return result("With \(giver.name)’s gift, \(recipient.name)’s pantry went from \(old) to \(new) \(unit).")
        }

        switch date.hour {
        case 6:
            let places = state.places
            guard let visit = places.lastVisit, visit.learned, visit.day == date.day,
                  let call = places.call, call.action == .visit, call.site == visit.site,
                  call.start + NeighbourShift.midpoint == tick, places.settledThrough == tick,
                  state.life.appointment?.cast == [visit.visitor.id] else { return nil }
            func record(_ entry: PlaceMemory) -> Bool {
                entry.site == visit.site && entry.person == visit.visitor.id
            }
            let old = prior.places.memories.first(where: record)?.count ?? 0
            guard let new = places.memories.first(where: record), new.last == date.day,
                  new.count == old + 1 else { return nil }
            let site = call.kind.title.lowercased()
            return result("\(visit.visitor.name)’s recorded visits to the \(site) rose from \(old) to \(new.count).")
        case 12:
            guard let choice = town.society.help, choice.modelled, choice.day == date.day,
                  let recipient = choice.recipient, let baker = after.holder(.baker),
                  let person = after.holder(recipient.role),
                  town.bookings.contains(where: { !$0.waiting && $0.call == choice.call }),
                  town.trade?.facts.contains(where: {
                      $0.tick == tick && $0.kind == .shared && $0.recipient == recipient
                  }) == true else { return nil }
            // Lunch belongs to the market pantry, separate from family gifts.
            return meal(baker, person, from: prior.neighbourhood.market.homes.portions(recipient.home),
                        to: town.market.homes.portions(recipient.home))
        case 19, 20:
            guard let offer = town.society.invitation, offer.provider == TeaRanker.version,
                  offer.day == date.day else { return nil }
            if date.hour == 19 {
                guard town.bookings.contains(where: { !$0.waiting && $0.call == .visit(offer.guest, .tea) }),
                      let host = after.holder(.tea), let guest = after.holder(offer.guest.role) else { return nil }
                return relationship(host, guest, afterMeeting: "After tea")
            }
            // The original evening list and a rules fallback can both have
            // slot zero. Require the ranked slot to match the booked pair.
            guard let visit = evening(prior), let call = prior.life.appointment, state.life.appointment == call,
                  let guest = after.person(visit.guest), let host = after.person(visit.host) else { return nil }
            if call.occasion == .lesson, let old = before.person(guest.id)?.lessons, guest.lessons > old {
                return result("With \(host.name)’s help, \(guest.name)’s lesson count rose from \(old) to \(guest.lessons).")
            }
            return relationship(guest, host, afterMeeting: "After the visit")
        default:
            guard let event = state.stories.history.last, event.tick == tick, event.learned,
                  prior.stories.current == event, event.kind != .rivalry, event.cast.count >= 2,
                  let a = after.person(event.cast[0]), let b = after.person(event.cast[1]) else { return nil }
            if event.kind.transfers {
                guard state.homes.transfers.contains(where: {
                    $0.tick == tick && $0.kind == .gift && $0.from == a.id && $0.to == b.id
                }), let old = prior.homes.account(for: b.id), let new = state.homes.account(for: b.id)
                else { return nil }
                return meal(a, b, from: old.portions, to: new.portions)
            }
            return relationship(a, b, afterMeeting: "After their meeting")
        }
    }
}
