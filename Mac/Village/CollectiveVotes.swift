extension CollectiveLedger {
    /// No budget, memory, language or GPU availability is required to keep
    /// the simulation moving. Give the owner the first half of each hour.
    mutating func localTurn(at tick: Int, in state: VillageState) {
        guard (lastTurn ?? -1) < tick - NeighbourShift.midpoint,
              (7...17).contains(VillageDate(ticks: tick).hour) else { return }
        var best: (Int, CollectiveIssue, Villager, CollectiveChoice)?
        for person in state.lineage.people {
            guard let offer = issue(for: person.id, in: state),
                  let mind = state.minds.mind(person.id) else { continue }
            let actor = person.id
            let traits = state.social.adapted(mind)
            let tie = state.social.inference(actor, about: offer.partner, at: tick)
            let history = reputation(offer.partner)
            let enthusiasm = (traits.generosity + traits.ambition + tie.reliability - traits.caution) / 4 + history * 2
            let rival = projects.contains { $0.id != offer.id && $0.status == .debating &&
                $0.supporters.contains(PlacePerson(person)) }
            let possibilities = offer.choices
            let decision: CollectiveChoice
            if possibilities.contains(.agree) {
                decision = enthusiasm >= 10 ? .agree : .decline
            } else if possibilities.contains(.propose) {
                decision = .propose
            } else if possibilities.contains(.work) {
                decision = .work
            } else if possibilities.contains(.withdraw) && rival && enthusiasm < 14 {
                decision = .withdraw
            } else if possibilities.contains(.postpone) && rival && traits.caution >= 58 {
                decision = .postpone
            } else if possibilities.contains(.object) && enthusiasm < (rival ? 24 : 12) {
                decision = .object
            } else if possibilities.contains(.supply) && enthusiasm >= 10 {
                decision = .supply
            } else if possibilities.contains(.fund) && enthusiasm >= 10 {
                decision = .fund
            } else if possibilities.contains(.back) && enthusiasm >= 9 {
                decision = .back
            } else { continue }
            // Vary who has the floor without consuming a draw from a
            // resident or from the household and market simulations.
            let rotation = (actor * 7 + state.neighbourhood.revision * 3) % 17
            let score = offer.priority + rotation + (decision == .work ? 10 : 0)
            if score > best?.0 ?? 0 { best = (score, offer, person, decision) }
        }
        if let (_, issue, person, decision) = best {
            record(decision, for: person, issue: issue, at: tick, source: "Neighbours")
        }
    }

    mutating func record(_ choice: CollectiveChoice, for person: Villager, issue: CollectiveIssue,
                         at tick: Int, source: String) {
        let model = source != "Neighbours"
        let actor = PlacePerson(person)
        var plan = issue.project
        let action: String
        lastTurn = tick
        if issue.choices.contains(.propose) {
            next += 1
            if choice == .propose {
                plan = CollectiveProject(id: plan.id, kind: plan.kind, street: plan.street, leader: actor,
                                         opened: tick, updated: tick, reason: plan.reason, repair: plan.repair,
                                         dedication: issue.project.dedication)
                if projects.count == Self.capacity, let i = projects.firstIndex(where: { !$0.status.active }) {
                    projects.remove(at: i)
                }
                projects.append(plan)
            }
        }
        if ![.wait, .postpone, .agree, .decline].contains(choice) {
            plan.opponents.removeAll { $0 == actor }
            plan.supporters.removeAll { $0 == actor }
            if choice != .object && choice != .withdraw { plan.supporters.append(actor) }
        }
        switch choice {
        case .propose: action = plan.repair ? "proposed a repair" : "proposed a new site"
        case .back: action = "backed the proposal"
        case .object:
            plan.opponents.append(actor)
            action = "opposed the proposal"
        case .work:
            plan.workers.append(actor)
            action = "offered skilled labour"
        case .supply:
            plan.pledgedHomes[actor.id] = person.home
            plan.suppliers.append(actor)
            action = "pledged a coin for materials"
        case .fund:
            plan.pledgedHomes[actor.id] = person.home
            plan.funders.append(actor)
            action = "pledged a coin for the work"
        case .withdraw:
            plan.release(actor)
            plan.workers.removeAll { $0 == actor }
            if actor == plan.leader {
                plan.status = .failed
                plan.request = nil
                action = "withdrew the proposal"
            } else { action = "withdrew support" }
        case .wait: action = "held off deciding"
        case .postpone:
            // A request suspends the order. The organiser must answer
            // before this household can be charged.
            plan.request = actor
            plan.requested = tick
            action = "asked for another day"
        case .agree:
            plan.earliestDay = plan.laterDay(at: tick)
            plan.request = nil
            action = "agreed to a later order"
        case .decline:
            if let donor = plan.request { plan.release(donor) }
            action = "declined the delay and released a pledge"
        }
        if let i = projects.firstIndex(where: { $0.id == plan.id }) {
            plan.updated = tick
            plan.revision += 1
            if choice != .wait { plan.model = plan.model || model }
            projects[i] = plan
        }
        let votes = "\(plan.supporters.count) for, \(plan.opponents.count) against"
        var tally = "\(votes). \(plan.shortage)."
        if choice == .agree, let day = plan.earliestDay { tally = "No payment before watched day \(day)." }
        if choice == .withdraw && actor == plan.leader { tally = "The organiser withdrew. No household was charged." }
        add(CollectiveEvent(id: issue.id, tick: tick, actor: actor, kind: plan.kind, street: plan.street,
                            action: action, note: issue.choices.contains(.propose) ? plan.reason : tally,
                            source: source, options: issue.choices.map(\.label), hasModel: model,
                            choice: choice, revision: issue.revision,
                            partner: issue.partner == actor.id ? nil : issue.partner,
                            tally: choice == .wait || choice == .propose ? nil : votes))
    }

    mutating func add(_ event: CollectiveEvent) {
        if events.count == Self.history { events.removeFirst() }
        events.append(event)
    }

    mutating func log(_ i: Int, at tick: Int, actor: PlacePerson? = nil, _ action: String, _ note: String) {
        projects[i].revision += 1
        projects[i].updated = tick
        let plan = projects[i]
        add(CollectiveEvent(id: plan.id, tick: tick, actor: actor ?? plan.leader,
                            kind: plan.kind, street: plan.street, action: action, note: note, source: "Village",
                            options: [], hasModel: plan.model))
    }
}
