extension CollectiveLedger {
    /// Keep the construction appointments on separate watched dates.
    /// Earlier paid kits and post deliveries retain their original terms.
    func permits(_ site: PlaceRecord, worker: Int, at tick: Int) -> Bool {
        guard let plan = projects.first(where: { $0.kind == site.kind && $0.status == .approved }) else { return true }
        guard plan.workers.first?.id == worker else { return false }
        return plan.shifts == 0 || site.last < VillageDate(ticks: tick).day
    }

    mutating func gather(_ tick: Int, life: inout VillageLife, town: Neighbourhood,
                         post: inout PostOffice, stories: VillageStories, places: VillagePlaces, council: VillageCouncil = .init(mode: .off)) {
        let hour = VillageDate(ticks: tick).hour, line = life.lineage
        guard enabled, (7...17).contains(hour), hour * 60 + 30 < VillageSeason(day: line.day).sunset,
              stories.current == nil, places.call == nil,
              life.appointment?.milestone == nil, life.appointment?.occasion != .lesson,
              post.call == nil || [9, 14, 16].contains(hour) else { return }
        for plan in inspectionOrder(council, places: places, season: VillageSeason(day: line.day)) where plan.status == .debating && plan.inspected == nil &&
            town.district.visible.contains(plan.street) {
            let people = [plan.leader] + (plan.opponents + plan.supporters).filter { $0 != plan.leader }
            let cast = people.compactMap { person -> Int? in
                guard let resident = line.person(person.id), SocialLedger.mobile(resident, day: line.day),
                      life.available(resident, in: town),
                      !(resident.trade == .carpenter && (town.trade?.pins == 1 ||
                          (hour == 17 && town.trade?.needsBoard == true))) else { return nil }
                return resident.id
            }
            guard cast.count >= 2 else { continue }
            // Preserve three seats while a third participant is still likely.
            if cast.count < 3 && tick - plan.opened < 6 * NeighbourShift.duration { continue }
            let group = Array(cast.prefix(3))
            post.call = nil
            life.appointment = FamilyCall(street: plan.street, occasion: .visit, cast: group)
            let dissenters = group.filter { id in plan.opponents.contains { $0.id == id } }
            call = CollectiveCall(id: plan.id, kind: plan.kind, street: plan.street, start: tick,
                                  cast: group, dissenters: dissenters)
            return
        }
    }

    mutating func settle(_ tick: Int, life: VillageLife, places: VillagePlaces, social: inout SocialLedger) {
        guard enabled else { return }
        if let call, call.start + NeighbourShift.midpoint == tick, call.cast == life.appointment?.cast,
           let i = projects.firstIndex(where: { $0.id == call.id }), projects[i].inspected == nil,
           let speaker = life.lineage.person(call.cast[0]) {
            projects[i].inspected = tick
            let others = call.cast.dropFirst().compactMap { life.lineage.person($0)?.name }
            log(i, at: tick, actor: PlacePerson(speaker), "inspected the site",
                "Met \(others.joined(separator: " and ")) to discuss the work. \(projects[i].shortage).")
        }
        guard let job = places.call, job.start + NeighbourShift.midpoint == tick, places.settledThrough == tick,
              job.action != .visit, job.action != .celebrate,
              let i = projects.firstIndex(where: { $0.kind == job.kind && $0.status == .approved }),
              let worker = projects[i].workers.first, life.appointment?.cast == [worker.id],
              let previous = projects[i].authorised, previous < tick else { return }
        let plan = projects[i], site = places.sites[job.site]
        guard plan.repair ? site.wear == 0 : site.progress == plan.shifts + 1 else { return }
        projects[i].shifts += 1
        if !site.built {
            log(i, at: tick, actor: worker, "finished a shift",
                "\(site.progress) of 3 shifts complete. \(site.supplies == 1 ? "One unit remains" : "Two units remain").")
            return
        }
        projects[i].status = .completed
        for person in plan.supporters {
            social.cooperation(person.id, with: plan.leader.id, at: tick, line: life.lineage)
            if worker.id != plan.leader.id {
                social.cooperation(person.id, with: worker.id, at: tick, line: life.lineage)
            }
        }
        log(i, at: tick, actor: worker, plan.repair ? "completed repairs" : "opened the site",
            "Work organised by \(plan.leader.name) is complete. The site is ready for visitors.")
    }
}
