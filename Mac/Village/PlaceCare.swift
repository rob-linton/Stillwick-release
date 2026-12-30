extension VillagePlaces {
    /// Age on watched midnights only. An accelerated page turn can change
    /// the keeper and the season, never charge decades of repairs.
    mutating func midnight(_ line: Lineage, date: VillageDate) {
        memories.removeAll { line.person($0.person) == nil }
        for i in sites.indices {
            var site = sites[i]
            site.lit = false
            if site.built {
                site.age += 1
                let planted = site.kind == .garden || site.kind == .tree
                let harsh = VillageSeason(day: line.day) == .winter
                if date.day - site.conditionDay >= (planted || harsh ? 2 : 4) {
                    site.wear = min(3, site.wear + 1)
                    site.conditionDay = date.day
                }
            }
            if let prior = site.custodian, line.person(prior.id) == nil {
                let family = line.people.first {
                    $0.stage(on: line.day).grown && ($0.parents.contains(prior.id) || $0.carers.contains(prior.id))
                }
                if let keeper = family ?? line.holder(site.kind.trade) ?? line.people.first(where: { $0.stage(on: line.day).grown }) {
                    site.predecessor = prior
                    site.custodian = PlacePerson(keeper)
                    site.transfers += 1
                    site.last = date.day
                }
            }
            sites[i] = site
        }
    }

    mutating func settle(_ tick: Int, life: VillageLife, post: PostOffice) {
        guard tick > settledThrough else { return }
        settledThrough = tick
        receive(tick, post: post)
        guard let call, call.start + NeighbourShift.midpoint == tick, let appointment = life.appointment else { return }
        var site = sites[call.site]
        let today = VillageDate(ticks: tick).day
        switch call.action {
        case .prepare, .build, .finish:
            site.progress += 1
            site.supplies -= 1
            if site.built { site.completed = life.lineage.day; site.conditionDay = today }
        case .repair, .tend:
            site.repairs += 1
            site.supplies -= 1
            site.wear = 0
            site.conditionDay = today
        case .visit, .celebrate:
            site.visits += 1
            site.lit = call.action == .celebrate
        }
        site.last = today
        sites[call.site] = site
        remember(appointment.cast, at: site, on: today, line: life.lineage)
    }
}
