extension CollectiveLedger {
    /// One public decision per half hour leaves room for private replies.
    /// Use the same menu at planning, admission and replay.
    func issue(for actor: Int, in state: VillageState) -> CollectiveIssue? {
        let now = state.neighbourhood.revision * NeighbourShift.midpoint
        let date = VillageDate(ticks: now)
        guard enabled, (7...17).contains(date.hour), (lastTurn ?? -1) < now,
              let person = state.lineage.person(actor), SocialLedger.mobile(person, day: state.lineage.day)
        else { return nil }
        if let job = projects.first(where: { $0.status == .approved && $0.workers.isEmpty &&
            $0.kind.trade == person.trade && state.neighbourhood.district.visible.contains($0.street) }),
           !events.suffix(12).contains(where: { $0.id == job.id && $0.actor.id == actor && $0.choice == .wait &&
               now - $0.tick < 4 * NeighbourShift.duration }) {
            return job.issue([.work, .wait], priority: 109)
        }
        if let plan = projects.first(where: { $0.canAnswer(at: now) &&
            $0.leader.id == actor && state.neighbourhood.district.visible.contains($0.street) }),
           let donor = plan.request {
            let topic = "\(donor.name) asks to delay the \(plan.kind.title.lowercased()) order by one day."
            let context = "Agree to keep the pledge until watched day \(plan.laterDay(at: now)) or later. Declining or leaving it unanswered for one day releases the pledge."
            return CollectiveIssue(id: plan.id, partner: donor.id, revision: plan.revision,
                                   choices: [.agree, .decline, .wait], context: topic + " " + context,
                                   topic: topic, priority: 108, project: plan)
        }
        var best: CollectiveIssue?
        if let draft = need(for: person, in: state, at: now) {
            let wear = state.places.sites.first { $0.kind == draft.kind }?.wear ?? 0
            let priority = state.council.priority(draft, wear: wear, recent: recentOrders.first?.street, season: state.season)
            best = draft.issue([.propose, .wait], priority: (draft.repair ? 93 : 90) + priority / 3)
        }
        for item in projects where item.status == .debating && state.neighbourhood.district.visible.contains(item.street) {
            guard events.last(where: { $0.id == item.id && $0.actor.id == actor && $0.choice != nil })
                .map({ now - $0.tick >= 2 * NeighbourShift.duration }) != false else { continue }
            let pledged = item.supporters.contains { $0.id == actor }
            let given = item.contributors
            let paying = given.contains { $0.id == actor }
            let working = item.workers.contains { $0.id == actor }
            var choices = [CollectiveChoice]()
            var score = 73
            if !working && !paying && item.workers.isEmpty && person.trade == item.kind.trade {
                choices.append(.work)
                score = 104
            }
            if !paying && !working && person.trade != item.kind.trade &&
               !given.contains(where: { state.lineage.person($0.id)?.home == person.home }),
               !projects.contains(where: { plan in plan.status == .debating &&
                   plan.contributors.contains { state.lineage.person($0.id)?.home == person.home } }),
               let index = Self.purse(actor, homes: state.homes, post: state.post),
               state.council.allows(state.homes.accounts[index], recent: recentOrders, season: state.season) {
                if item.suppliers.isEmpty { choices.append(.supply) }
                if !item.repair && item.funders.isEmpty { choices.append(.fund) }
                if !choices.isEmpty { score = max(96, score) }
            }
            if !pledged && item.supporters.count < 5 {
                choices.append(.back)
                if item.supporters.count < 3 { score = max(91, score) }
            }
            if !pledged && item.opponents.count < 4 && !item.opponents.contains(where: { $0.id == actor }) {
                choices.append(.object)
            }
            if pledged && (actor != item.leader.id || call?.id != item.id) {
                if paying && item.requested == nil && actor != item.leader.id {
                    choices.append(.postpone)
                    score = max(97, score)
                }
                choices.append(.withdraw)
            }
            if choices.isEmpty { continue }
            // Once everyone has spoken, only an occasional reconsideration.
            if score < 90 && !date.hour.isMultiple(of: 4) { continue }
            if state.council.mode != .off && score >= 90 {
                let wear = state.places.sites.first { $0.kind == item.kind }?.wear ?? 0
                let boost = state.council.priority(item, wear: wear, recent: recentOrders.first?.street, season: state.season)
                score = min(107, score + boost / 2)
            }
            let issue = item.issue(choices + [.wait], priority: score)
            if score > best?.priority ?? 0 { best = issue }
        }
        return best
    }

    static func purse(_ actor: Int, homes: HouseholdEconomy, post: PostOffice) -> Int? {
        guard let i = homes.index(actor) else { return nil }
        let purse = homes.accounts[i]
        guard purse.coins > purse.need + 2, !post.goals.contains(where: {
            $0.status.active && purse.members.contains($0.owner)
        }) else { return nil }
        return i
    }
}

extension CollectiveProject {
    /// The village checks the precise receipt time. A presentation can
    /// be up to two seconds ahead of the owner when it gets the answer.
    func canAnswer(at tick: Int) -> Bool {
        guard status == .debating, request != nil, let requested else { return false }
        return tick >= requested && tick - requested < SocialLedger.day
    }

    var contributors: [PlacePerson] { funders + suppliers }
    var voted: Bool { supporters.count >= 3 && supporters.count > opponents.count }
    var ready: Bool { request == nil && voted && inspected != nil && !workers.isEmpty && !suppliers.isEmpty && (repair || !funders.isEmpty) }

    func laterDay(at tick: Int) -> Int {
        max(VillageDate(ticks: tick).day, VillageDate(ticks: opened).day + 1) + 1
    }

    func issue(_ options: [CollectiveChoice], priority: Int) -> CollectiveIssue {
        let action = repair ? "repair" : "build"
        let topic = "\(leader.name) could organise work to \(action) the \(kind.title.lowercased()) on \(street.rawValue)."
        let cost = repair ? "One coin for materials." : "One coin for materials and one for the work, from different homes."
        let text = "\(topic) \(reason) \(supporters.count) for, \(opponents.count) against. \(shortage). \(cost)"
        return CollectiveIssue(id: id, partner: leader.id, revision: revision, choices: options,
                               context: text, topic: topic, priority: priority, project: self)
    }
}

extension CollectiveIssue {
    func admissible(at tick: Int) -> Bool {
        !choices.contains(.agree) || project.canAnswer(at: tick)
    }
}
