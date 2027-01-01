extension SocialLedger {
    /// Only additional hours. Protect stories, ceremonies, postal flights,
    /// lessons, projects and confirmed shifts.
    mutating func open(_ tick: Int, life: inout VillageLife, town: Neighbourhood,
                       homes: HouseholdEconomy, stories: inout VillageStories,
                       post: inout PostOffice, places: VillagePlaces) {
        let date = VillageDate(ticks: tick)
        if date.hour == 0 { midnight(tick, line: life.lineage) }
        guard !commitments.isEmpty else { return }
        for i in commitments.indices where commitments[i].status == .proposed &&
            tick - commitments[i].id >= Self.day {
            note(i, at: tick, as: .expired)
        }
        guard Self.hours.contains(date.hour) else { return }
        let due = tick + Self.half
        for i in commitments.indices {
            let item = commitments[i]
            guard item.due == due, item.status == .accepted || item.status == .deferred else { continue }
            // Unbooked postal work may wait in three daytime windows.
            // The letter keeps its exact step and no stock is reserved.
            let spare = post.call?.goal == nil || [8, 12, 16].contains(date.hour)
            let block: MeetingBlock?
            if stories.current != nil { block = .occupied }
            else if places.call != nil { block = .project }
            else if !spare { block = .post }
            else if life.appointment?.milestone != nil { block = .ceremony }
            else if life.appointment?.occasion == .lesson { block = .lesson }
            else { block = item.obstacle(life, town: town, homes: homes, hour: date.hour) }
            if let block {
                commitments[i].attempts += 1
                if tick - item.id >= 3 * Self.day {
                    note(i, at: tick, as: .broken, blocker: adaptive ? block : nil)
                    outcome(item, kept: false, tick: tick, line: life.lineage)
                } else {
                    // A substitution can need four independent replies. Leave
                    // two hours for them before retrying the original plan.
                    let pause = adaptive && item.kind == .share && item.helper == nil ? 3 * Self.half : 0
                    let later = nextTime(after: tick + pause, kind: item.kind)
                    note(i, at: tick, as: .deferred, due: later, blocker: adaptive ? block : nil)
                }
                continue
            }
            // The everyday rota was only a suggested activity. It has
            // spent nothing, and its independent postal flight still flies.
            post.call = nil
            let lanes = town.district.visible
            let street = item.street ?? lanes[(date.day + date.hour + item.actor) % lanes.count]
            stories.reserve(item, at: due, street: street, life: &life)
            note(i, at: tick, as: .scheduled, due: due)
        }
    }

    mutating func settle(_ tick: Int, life: VillageLife, stories: VillageStories) {
        guard let i = commitments.firstIndex(where: { $0.status == .scheduled && $0.due == tick }) else { return }
        let item = commitments[i]
        let done = stories.history.last.map { $0.tick == tick && item.matches($0) } ?? false
        note(i, at: tick, as: done ? .kept : .broken, due: tick, blocker: !done && adaptive ? .missed : nil)
        outcome(item, kept: done, tick: tick, line: life.lineage)
    }

    private mutating func midnight(_ tick: Int, line: Lineage) {
        for i in commitments.indices where commitments[i].status.open {
            let item = commitments[i]
            if line.person(item.actor) == nil || line.person(item.partner) == nil ||
                item.helper.map({ line.person($0) == nil }) == true {
                note(i, at: tick, as: .departed)
            }
        }
        plans.removeAll {
            guard line.person($0.actor) != nil && ($0.target.map { line.person($0) != nil } ?? true) else { return true }
            let days = $0.horizon == .today ? 1 : $0.horizon == .week ? 7 : 90
            return tick - $0.tick >= days * Self.day
        }
        relationships.removeAll { line.person($0.actor) == nil || line.person($0.partner) == nil }
        for i in relationships.indices {
            let a = relationships[i].actor, b = relationships[i].partner
            if !Self.eligible(a, b, in: line) { relationships[i].attraction = 0 }
        }
        knowledge.removeAll { line.person($0.actor) == nil || tick - $0.origin >= 3 * Self.day }
    }
}

extension SocialCommitment {
    func canMeet(_ life: VillageLife, town: Neighbourhood, homes: HouseholdEconomy, hour: Int) -> Bool {
        obstacle(life, town: town, homes: homes, hour: hour) == nil
    }

    func matches(_ event: StoryEvent) -> Bool {
        event.kind == activity && event.cast == performers && (street == nil || street == event.street) &&
            event.sponsor == (helper == nil ? nil : actor) && event.agreedFee == (helper == nil ? nil : fee)
    }

    func obstacle(_ life: VillageLife, town: Neighbourhood, homes: HouseholdEconomy, hour: Int) -> MeetingBlock? {
        let lanes = town.district.visible
        if lanes.isEmpty || street.map(lanes.contains) == false { return .absentStreet }
        if hour * 60 + 30 >= VillageSeason(day: life.lineage.day).sunset { return .sunset }
        let repair = town.trade?.pins == 1 || (hour == 17 && town.trade?.needsBoard == true)
        for id in performers {
            guard let person = life.lineage.person(id), SocialLedger.mobile(person, day: life.lineage.day),
                  life.available(person, in: town) else { return .shift }
            if person.trade == .carpenter && repair { return .repair }
        }
        guard kind == .share else { return nil }
        guard let a = homes.account(for: helper ?? actor), let b = homes.account(for: partner),
              a.home != b.home else { return .household }
        if helper != nil {
            guard let payer = homes.account(for: actor), payer.home != a.home,
                  payer.home != b.home else { return .household }
            if payer.coins < fee { return .fee }
        }
        // Breakfast settles at 07:30. Only promise portions afterwards.
        if hour <= 7 || a.spare == 0 { return .portion }
        if b.room == 0 { return .full }
        return nil
    }
}
