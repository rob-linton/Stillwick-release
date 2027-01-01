extension CollectiveLedger {
    /// The trade holder can see today's gap in their own work. Once a
    /// landmark exists its keeper or maker can also report actual wear.
    func need(for actor: Villager, in state: VillageState, at now: Int) -> CollectiveProject? {
        let visible = state.neighbourhood.district.visible
        let open = projects.filter { $0.status.active }
        guard !visible.isEmpty, open.filter({ visible.contains($0.street) }).count < 3,
              !open.contains(where: { $0.leader.id == actor.id }) else { return nil }
        let sites = state.places.sites
        let date = VillageDate(ticks: now)
        var best: (Int, CollectiveProject)?
        for (index, kind) in PlaceKind.allCases.enumerated() {
            let site = sites.first { $0.kind == kind }
            guard actor.trade == kind.trade || site?.custodian?.id == actor.id,
                  !open.contains(where: { $0.kind == kind }),
                  !projects.contains(where: { $0.kind == kind && $0.status == .failed && VillageDate(ticks: $0.updated).day == date.day }),
                  !events.suffix(10).contains(where: { $0.actor.id == actor.id && $0.kind == kind &&
                      $0.choice == .wait && now - $0.tick < 6 * NeighbourShift.duration }) else { continue }
            let reason: String, street: Visit, urgency: Int
            if let site {
                guard site.supplies == 0, visible.contains(site.street), !site.built || site.wear >= 1 else { continue }
                let condition = ["sound", "weathered", "due for repair", "closed"]
                reason = site.built ? "The site is \(condition[site.wear]) after \(site.visits) visits." :
                    "The site was set aside, but nobody has paid for a kit yet."
                street = site.street
                urgency = site.built ? site.wear + 1 : 5
            } else {
                // The opening bench is the original starter kit. Count
                // proposed sites as well as built ones when choosing lanes.
                guard kind != .bench, !sites.isEmpty,
                      let gap = kind.gap(in: state) else { continue }
                func count(_ street: Visit) -> Int {
                    sites.filter { $0.street == street }.count +
                        open.filter { project in !project.repair && project.status == .debating &&
                            project.street == street && !sites.contains { $0.kind == project.kind } }.count
                }
                let minimum = visible.map(count).min()!
                let candidates = visible.filter { count($0) == minimum }
                street = candidates[(actor.id + date.day) % candidates.count]
                urgency = 2
                reason = gap
            }
            if urgency > best?.0 ?? 0 {
                var plan = CollectiveProject(id: next * 8 + index, kind: kind, street: street, leader: PlacePerson(actor),
                                             opened: now, updated: now, reason: reason, repair: site?.built ?? false)
                if let site, !site.built {
                    plan.dedication = site.dedication
                } else if !plan.repair && kind == .tree, let loss = state.life.recent.last(where: { $0.kind == .death }) {
                    plan.dedication = PlacePerson(id: loss.subject, look: loss.appearance)
                }
                best = (urgency, plan)
            }
        }
        return best?.1
    }
}

private extension PlaceKind {
    func gap(in state: VillageState) -> String? {
        let young = state.lineage.people.filter { !$0.stage(on: state.lineage.day).grown }.count
        switch self {
        case .bench: return nil
        case .tree:
            guard let death = state.life.recent.last(where: { $0.kind == .death }) else { return nil }
            let lost = PlacePerson(id: death.subject, look: death.appearance)
            return "There is no memorial for \(lost.name)."
        case .pier: return state.neighbourhood.fish == 0 ?
            "The fish counter is empty and there is no pier." : "The fisher still works without a landing."
        case .library: return young == 0 ? nil : "\(young) young residents have no lending shelf."
        case .clock: return "The \(state.homes.accounts.count) households have no public clock for meeting times."
        case .garden: return "The streets have no public flower garden."
        case .festival: return "There is nowhere to hold the lantern festival."
        case .bakery: return "The bakery serves the market without a sign."
        }
    }
}
