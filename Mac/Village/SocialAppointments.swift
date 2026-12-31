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
            let ready = !town.district.visible.isEmpty && stories.current == nil && places.call == nil && spare &&
                life.appointment?.milestone == nil && life.appointment?.occasion != .lesson
            guard ready, item.canMeet(life, town: town, homes: homes, hour: date.hour) else {
                commitments[i].attempts += 1
                if tick - item.id >= 3 * Self.day {
                    note(i, at: tick, as: .broken)
                    outcome(item, kept: false, tick: tick, line: life.lineage)
                } else {
                    note(i, at: tick, as: .deferred, due: nextTime(after: tick, kind: item.kind))
                }
                continue
            }
            // The everyday rota was only a suggested activity. It has
            // spent nothing, and its independent postal flight still flies.
            post.call = nil
            let lanes = town.district.visible
            let street = lanes[(date.day + date.hour + item.actor) % lanes.count]
            stories.reserve(item, at: due, street: street, life: &life)
            note(i, at: tick, as: .scheduled, due: due)
        }
    }

    mutating func settle(_ tick: Int, life: VillageLife, stories: VillageStories) {
        guard let i = commitments.firstIndex(where: { $0.status == .scheduled && $0.due == tick }) else { return }
        let item = commitments[i]
        let done = stories.history.last.map { $0.tick == tick && $0.kind == item.kind && $0.cast == item.cast } ?? false
        note(i, at: tick, as: done ? .kept : .broken, due: tick)
        outcome(item, kept: done, tick: tick, line: life.lineage)
    }

    private mutating func midnight(_ tick: Int, line: Lineage) {
        for i in commitments.indices where commitments[i].status.open {
            let item = commitments[i]
            if line.person(item.actor) == nil || line.person(item.partner) == nil {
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
        let repair = town.trade?.pins == 1 || (hour == 17 && town.trade?.needsBoard == true)
        guard !town.district.visible.isEmpty, hour * 60 + 30 < VillageSeason(day: life.lineage.day).sunset,
              cast.allSatisfy({ id in
            guard let person = life.lineage.person(id), SocialLedger.mobile(person, day: life.lineage.day),
                  person.trade != .carpenter || !repair else { return false }
            return life.available(person, in: town)
        }) else { return false }
        // Breakfast settles at 07:30, so only promise portions afterwards.
        return kind != .share || (hour > 7 && homes.canGive(from: actor, to: partner))
    }
}
