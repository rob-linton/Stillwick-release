extension CollectiveLedger {
    /// A pledge has no monetary effect until the entire order can be
    /// fulfilled. Allocate at most one cart load per watched day.
    mutating func open(_ tick: Int, life: VillageLife, town: Neighbourhood, places: inout VillagePlaces,
                       homes: inout HouseholdEconomy, post: PostOffice, council: VillageCouncil = .init(mode: .off),
                       archive: ((AlternativeTrial) -> Void)? = nil) {
        call = nil
        guard enabled else { return }
        let date = VillageDate(ticks: tick)
        let line = life.lineage
        let prior = recentOrders
        let season = VillageSeason(day: line.day)
        for i in projects.indices where projects[i].status.active {
            reconsider(i, at: tick, line: line, places: places, homes: homes, post: post,
                       council: council, prior: prior)
        }
        guard (7...17).contains(date.hour), town.trade?.condition == .ready,
              !projects.contains(where: { $0.authorised.map { VillageDate(ticks: $0).day == date.day } == true })
        else { return }
        var winner: Int?, high = Int.min
        var competing = [Int]()
        var options = [AlternativeTrial.Bid]()
        for (i, plan) in projects.enumerated() where plan.status == .debating && plan.ready {
            let elapsed = date.day - VillageDate(ticks: plan.opened).day
            guard elapsed > 0, date.day >= (plan.earliestDay ?? 0), town.district.visible.contains(plan.street) else { continue }
            let wear = places.sites.first { $0.kind == plan.kind }?.wear ?? 0
            guard !plan.repair || wear >= 2 else { continue }
            let votes = plan.supporters.count - plan.opponents.count
            let score = 4 * votes + 2 * elapsed + (wear == 3 ? 9 : 0) + reputation(plan.leader.id)
            let adjusted = score + council.priority(plan, wear: wear, recent: prior.first?.street, season: season)
            if archive != nil, council.mode.usesAlternatives, !council.projection {
                options.append(.init(id: plan.id, place: plan.kind, street: plan.street, repair: plan.repair,
                                     wear: wear, score: score, actual: adjusted))
            }
            competing.append(i)
            if adjusted > high { winner = i; high = adjusted }
        }
        guard let i = winner else { return }
        let plan = projects[i]
        let accounts = plan.contributors.compactMap { Self.purse($0.id, homes: homes, post: post) }
        guard accounts.count == (plan.repair ? 1 : 2), Set(accounts).count == accounts.count,
              let worker = plan.workers.first else { return }
        if plan.repair {
            guard let site = places.sites.firstIndex(where: { $0.kind == plan.kind }),
                  places.sites[site].supplies == 0 else { return }
            places.sites[site].supplies = 1
        } else if let index = places.sites.firstIndex(where: { $0.kind == plan.kind }) {
            // An unfunded site from a previous version keeps its original
            // address, founder and dedication. No second foundation.
            let site = places.sites[index]
            guard !site.built, site.supplies == 0, site.progress == 0, site.street == plan.street else { return }
            places.sites[index].contributors = plan.contributors
            places.sites[index].supplies = 3
        } else {
            var site = PlaceRecord(id: places.sites.count, kind: plan.kind, street: plan.street,
                                   founder: plan.leader, day: line.day, start: tick, custodian: worker)
            if plan.kind == .tree {
                guard let lost = plan.dedication else { return }
                site.dedication = lost
            }
            site.contributors = plan.contributors
            site.supplies = 3
            places.sites.append(site)
        }
        for index in accounts { homes.spend(1, at: index) }
        if options.count > 1 {
            archive?(.init(tick: tick, selected: plan.id, options: options, recent: prior.first?.street,
                           prolonged: council.recent(\.closedHalfHours) >= 48))
        }
        projects[i].status = .approved
        projects[i].authorised = tick
        let rebate = plan.repair && council.reserve(in: prior, season: season) > 0 && homes.fund > 24 &&
            places.sites.contains { $0.kind == plan.kind && $0.wear == 3 }
        if rebate, let donor = accounts.first {
            homes.pay(1, to: donor)
            projects[i].reimbursed = true
        }
        var cost = plan.repair ? "One household paid one coin." : "Two households paid one coin each."
        if rebate { cost += " The repair reserve repaid the household." }
        let terms = council.condition.map { " with " + $0.title.lowercased() } ?? ""
        let rule = council.rule(in: season).map { " Under " + $0.title.lowercased() + terms + "." } ?? ""
        for j in competing where j != i {
            log(j, at: tick, "waited for the next cart",
                "\(plan.kind.title) took today’s load after comparing votes, urgency, time waiting and past results. No charge here.\(rule)")
        }
        log(i, at: tick, "secured the order",
            "\(plan.supporters.count) for, \(plan.opponents.count) against. \(cost) \(worker.name) offered the work.\(rule)")
    }

    private mutating func reconsider(_ i: Int, at tick: Int, line: Lineage, places: VillagePlaces,
                                     homes: HouseholdEconomy, post: PostOffice,
                                     council: VillageCouncil, prior: [CollectiveProject]) {
        let plan = projects[i]
        // A trade can change hands during an order. Ask the new holder
        // independently, even if a kit has already reached the site.
        if let worker = plan.workers.first, line.person(worker.id)?.trade != plan.kind.trade {
            projects[i].workers = []
            log(i, at: tick, "lost a worker", "The trade changed hands. A new volunteer is needed.")
        }
        guard plan.status == .debating else { return }
        let problem: String?
        if line.person(plan.leader.id) == nil {
            problem = "The organiser left. No pledges were charged."
        } else if places.sites.contains(where: { $0.kind == plan.kind && $0.supplies > 0 }) {
            problem = "A kit arrived separately. No pledges were charged."
        } else if tick - plan.opened >= 6 * SocialLedger.day {
            problem = "\(plan.shortage). The six-day window elapsed with no charge."
        } else { problem = nil }
        if let problem {
            projects[i].status = .failed
            projects[i].request = nil
            log(i, at: tick, "saw the proposal close", problem)
            return
        }
        projects[i].supporters.removeAll { line.person($0.id) == nil }
        projects[i].opponents.removeAll { line.person($0.id) == nil }
        if projects[i].supporters.count != plan.supporters.count || projects[i].opponents.count != plan.opponents.count {
            log(i, at: tick, "recounted support", "Only residents who are still here can vote.")
        }
        var payers = Set<Int>()
        for actor in plan.contributors {
            let expired = plan.request == actor && tick - (plan.requested ?? tick) >= SocialLedger.day
            let moved = plan.pledgedHomes[actor.id] != homes.account(for: actor.id)?.home
            if !expired && !moved, let index = Self.purse(actor.id, homes: homes, post: post),
               council.allows(homes.accounts[index], recent: prior, season: VillageSeason(day: line.day)),
               payers.insert(index).inserted { continue }
            projects[i].release(actor)
            log(i, at: tick, actor: actor, "had a pledge released",
                expired ? "No answer came in a day. No money changed hands." :
                moved ? "The original household changed. No money changed hands." :
                          "The household no longer qualifies. No money changed hands.")
        }
    }
}
