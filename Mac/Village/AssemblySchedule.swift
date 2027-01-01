extension VillageCouncil {
    /// Reserve at most one daytime meeting on either side of lunch. Never
    /// change a ceremony, project inspection, lesson, purchase or promise.
    mutating func scheduleAssembly(_ tick: Int, life: inout VillageLife, town: Neighbourhood,
                                   post: inout PostOffice, stories: VillageStories,
                                   places: VillagePlaces, collective: CollectiveLedger) {
        assembly = nil
        let date = VillageDate(ticks: tick), hour = date.hour, line = life.lineage
        let streets = town.district.visible
        guard mode.hasCouncil, !streets.isEmpty, (8...17).contains(hour),
              hour * 60 + 30 < VillageSeason(day: line.day).sunset,
              stories.current == nil, places.call == nil, collective.call == nil,
              life.appointment?.milestone == nil, life.appointment?.occasion != .lesson,
              post.call?.goal == nil || [8, 13, 16].contains(hour) else { return }
        if let lastAssembly, VillageDate(ticks: lastAssembly).day == date.day {
            guard hour >= 12, VillageDate(ticks: lastAssembly).hour < 12,
                  tick - lastAssembly >= 4 * NeighbourShift.duration else { return }
        }
        let after = lastAssemblyEvent ?? -1
        let fresh = events.reversed().filter {
            $0.tick > after && $0.tick < tick && tick - $0.tick <= SocialLedger.day &&
                $0.kind != .departure && $0.choice != .wait && $0.choice?.isInquiry != true
        }
        guard !fresh.isEmpty || mode.usesHistory || mode.usesInquiries else { return }
        let workshop = town.trade?.pins == 1 || (hour == 17 && town.trade?.needsBoard == true)
        let free = line.people.filter {
            SocialLedger.mobile($0, day: line.day) && life.available($0, in: town) &&
                !($0.trade == .carpenter && workshop)
        }.map(\.id)
        guard free.count >= 2 else { return }
        let home = streets[(date.day + (hour < 12 ? 0 : 1)) % streets.count]
        let study = fresh.contains(where: { $0.kind == .succession }) ? nil :
            fieldwork(at: tick, home: home, streets: streets, free: free, line: line)
        guard let call = study ?? nextAssembly(fresh, at: tick, on: home, free: free) else { return }
        // As with an inspection, the proposed postal shift has not been
        // settled. No letter, payment, goal or scheduled flight changes.
        post.call = nil
        life.appointment = FamilyCall(street: call.street, occasion: .visit, cast: call.cast)
        assembly = call
        lastAssembly = tick
        lastAssemblyEvent = call.event
    }

    private func nextAssembly(_ fresh: [CouncilEvent], at tick: Int, on street: Visit,
                              free: [Int]) -> AssemblyCall? {
        // A fresh appointment can supersede an older ballot. Pass the
        // ledger only between the actual departing and incoming members.
        if let transfer = fresh.first(where: { $0.kind == .succession }) {
            return appointment(for: transfer, at: tick, on: street, free: free)
        }
        if let call = encounter(fresh, at: tick, on: street, free: free) { return call }
        let petition = fresh.first {
            $0.id == motion?.id && $0.kind == .vote && $0.choice != nil && $0.choice != .decline
        }
        guard let chosen = fresh.first(where: { [.election, .enacted, .review].contains($0.kind) }) ??
            petition ?? fresh.first(where: { $0.kind == .vote || $0.kind == .argument }) else { return nil }
        return appointment(for: chosen, at: tick, on: street, free: free)
    }

    func appointment(for event: CouncilEvent, at tick: Int, on street: Visit,
                     free: [Int], encounter: AssemblyEncounter? = nil) -> AssemblyCall? {
        var cast = [Int]()
        func invite(_ id: Int?) {
            if let id, free.contains(id), !cast.contains(id) { cast.append(id) }
        }
        invite(event.actor.id)
        invite(event.partner)
        let kind: AssemblyCall.Occasion
        if event.kind == .succession {
            guard cast.count == 2 else { return nil }
            kind = .handover
        } else {
            let chairs = seats.map(\.person.id)
            let participants = events.reversed().filter {
                $0.id == event.id && $0.choice != .wait && $0.kind != .departure
            }.map(\.actor.id)
            for id in participants + chairs { invite(id) }
            guard !cast.isEmpty else { return nil }
            let start = tick / NeighbourShift.duration % free.count
            for id in free[start...] + free[..<start] { invite(id) }
            if let encounter {
                kind = encounter.occasion
                guard cast.count >= kind.places.lowerBound else { return nil }
            } else if event.kind == .enacted || event.kind == .election ||
                event.kind == .vote && (event.choice == nil || event.choice == .decline) {
                kind = .notice
            } else if event.kind == .vote && event.id == motion?.id {
                kind = .petition
            } else {
                guard cast.count >= 3 else { return nil }
                kind = .council
            }
            cast = Array(cast.prefix(kind.places.upperBound))
        }
        let against = cast.filter { id in
            guard let choice = events.last(where: {
                $0.id == event.id && $0.actor.id == id && $0.kind == .argument
            })?.choice else { return false }
            return [.oppose, .reject, .retain].contains(choice)
        }
        return AssemblyCall(occasion: kind, street: street, start: tick, event: event.tick,
                            cast: cast, policy: event.policy, dissenters: against, encounter: encounter)
    }
}
