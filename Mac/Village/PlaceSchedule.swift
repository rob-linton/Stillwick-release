extension VillagePlaces {
    mutating func open(_ tick: Int, life: inout VillageLife, town: Neighbourhood,
                       homes: inout HouseholdEconomy, post: inout PostOffice, stories: VillageStories,
                       collective: CollectiveLedger = CollectiveLedger(enabled: false)) {
        call = nil
        let line = life.lineage, date = VillageDate(ticks: tick), hour = date.hour
        let choice = pending
        pending = nil
        if hour == 0 { midnight(line, date: date) }
        guard (6...17).contains(hour) else { return }
        // Keep the original bench and every already paid shift. Thereafter
        // buying a kit belongs to the households that volunteered it.
        if !collective.enabled || sites.isEmpty {
            provision(tick, life: life, town: town, homes: &homes, post: post)
        }
        guard stories.current == nil, life.appointment?.milestone == nil,
              life.appointment?.occasion != .lesson else { return }
        let lanes = town.district.visible
        let open = sites.filter { lanes.contains($0.street) }
        guard !open.isEmpty else { return }
        let free = line.people.filter { person in
            guard person.trade != .smith, person.trade != .apprentice, life.available(person, in: town),
                  !(person.trade == .carpenter && (town.trade?.pins == 1 || (hour == 17 && town.trade?.needsBoard == true)))
            else { return false }
            return hour >= 12 || !line.events.contains {
                ($0.kind == .death || $0.kind == .retirement) && $0.trade != nil && $0.trade == person.trade
            }
        }
        func book(_ site: PlaceRecord, _ action: PlaceAction, _ people: [Int]) {
            // The post has only proposed an assignment. Its independent
            // flights and plans remain active and no stamp has been spent.
            post.call = nil
            life.appointment = FamilyCall(street: site.street, occasion: people.count == 2 ? .stroll : .work, cast: people)
            call = PlaceCall(site: site.id, kind: site.kind, action: action, street: site.street, start: tick)
        }
        if hour == 6, let menu = PlaceMenu(self, line: line, lanes: lanes, date: date),
           free.contains(where: { $0.id == menu.visitor.id }) {
            let index = choice.flatMap { item -> Int? in
                guard item.revision + 1 == town.revision, menu.options.indices.contains(item.label),
                      menu.options[item.label].id == item.site else { return nil }
                return item.label
            }
            let site = menu.options[index ?? (date.day / 3) % menu.options.count]
            visit(menu.visitor, site: site, learned: index != nil, date: date)
            book(site, .visit, [menu.visitor.id])
            return
        }

        // Rotate a morning and an afternoon opening so even a counter
        // holder with fixed shifts gets a turn. Leave the other hours
        // to letters unless there is no job waiting.
        let reserved = hour == [7, 8, 9, 11, 12][date.day % 5] ||
            hour == [13, 14, 16, 17][date.day % 4]
        if reserved || post.call == nil && (date.day + hour) % 3 != 0 {
            for site in open.sorted(by: { ($0.built ? $0.wear : 4) > ($1.built ? $1.wear : 4) }) where site.supplies > 0 && (!site.built || site.wear >= 2) {
                guard let maker = free.first(where: { $0.trade == site.kind.trade && $0.stage(on: line.day).grown })
                else { continue }
                guard collective.permits(site, worker: maker.id, at: tick) else { continue }
                let jobs: [PlaceAction] = [.prepare, .build, .finish]
                let care: PlaceAction = site.kind == .tree || site.kind == .garden ? .tend : .repair
                book(site, site.built ? care : jobs[site.progress], [maker.id])
                return
            }
        }

        guard reserved || post.call == nil else { return }
        if hour >= 12, let festival = open.first(where: { $0.kind == .festival && $0.built && $0.wear < 3 }),
           date.day - festival.last >= 5, free.count >= 2 {
            book(festival, .celebrate, Array(free.suffix(2)).map(\.id))
            return
        }
        guard (reserved || [8, 11, 13, 16, 17].contains(hour)), !free.isEmpty else { return }
        let destinations = open.filter { $0.built && $0.wear < 3 && $0.kind != .festival && $0.last < date.day }
        guard !destinations.isEmpty else { return }
        let site = destinations.min { $0.last < $1.last }!
        let pairs = free.filter { a in free.contains { $0.id == (a.partner ?? a.guardian) } }
        if site.kind == .bench, !pairs.isEmpty {
            let a = pairs[date.day % pairs.count]
            if let b = a.partner ?? a.guardian {
                book(site, .visit, [a.id, b])
                return
            }
        }
        let visitor = free[(date.day + hour) % free.count]
        book(site, .visit, [visitor.id])
    }

    private mutating func visit(_ guest: Villager, site: PlaceRecord, learned: Bool, date: VillageDate) {
        let known = memories.contains { $0.site == site.id && $0.person == guest.id }
        lastVisit = PlaceDecision(visitor: PlacePerson(guest), site: site.id, day: date.day,
                                  learned: learned, remembered: known)
    }
}
