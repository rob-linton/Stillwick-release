extension CollectiveLedger {
    func matches(_ record: CognitionRecord) -> Bool {
        guard let event = events.last, record.kind == .civic,
              let menu = record.considered, let decision = record.stance.collectiveChoice else { return false }
        return event.choice == decision && event.actor.id == record.actor && event.id == record.agreement &&
            event.tick == record.tick && event.partner == record.partner && event.revision == record.civicRevision &&
            menu.compactMap { $0.collectiveChoice?.label } == event.options && event.hasModel && event.source == record.model
    }

    func valid(in state: VillageState) -> Bool {
        guard enabled else { return self == CollectiveLedger(enabled: false) }
        let line = state.lineage
        func known(_ actor: PlacePerson) -> Bool {
            (0..<line.nextID).contains(actor.id) && (0...255).contains(actor.look) &&
                line.person(actor.id).map { $0.appearance == actor.look } != false
        }
        let open = projects.filter { $0.status.active }
        guard (1...state.neighbourhood.revision + 1).contains(next),
              projects.count <= Self.capacity, events.count <= Self.history,
              Set(open.map(\.kind)).count == open.count,
              zip(projects, projects.dropFirst()).allSatisfy({ $0.id < $1.id }),
              zip(events, events.dropFirst()).allSatisfy({ $0.tick <= $1.tick }),
              lastTurn == events.last(where: { $0.choice != nil })?.tick else { return false }
        for item in projects {
            let people = item.supporters + item.opponents
            let pledges = item.contributors + item.workers
            guard item.id > 0, item.id / 8 < next, item.id % 8 == PlaceKind.allCases.firstIndex(of: item.kind),
                  item.opened > 0, item.opened <= item.updated, item.updated <= state.elapsed,
                  item.inspected.map({ $0 > item.opened && $0 <= item.updated }) != false,
                  item.authorised.map({ $0 > (item.inspected ?? 0) && $0 <= item.updated }) != false,
                  (item.status == .approved || item.status == .completed) == (item.authorised != nil),
                  (1...state.neighbourhood.revision + 1).contains(item.revision),
                  !item.reason.isEmpty, item.reason.utf8.count < 256, known(item.leader),
                  (item.dedication != nil) == (item.kind == .tree && !item.repair),
                  item.dedication.map(known) != false, item.status == .failed || item.supporters.contains(item.leader),
                  item.supporters.count <= 24, item.opponents.count <= 4,
                  item.funders.count <= (item.repair ? 0 : 1), item.suppliers.count <= 1, item.workers.count <= 1,
                  people.allSatisfy(known), Set(people.map(\.id)).count == people.count,
                  pledges.allSatisfy(item.supporters.contains), item.contributors.first != item.contributors.last || item.contributors.count != 2,
                  (0...(item.repair ? 1 : 3)).contains(item.shifts),
                  item.status == .completed || item.shifts < (item.repair ? 1 : 3) else { return false }
            guard Set(item.contributors.map(\.id)) == Set(item.pledgedHomes.keys),
                  Set(item.pledgedHomes.values).count == item.contributors.count,
                  item.pledgedHomes.values.allSatisfy({ $0 >= 0 }) else { return false }
            if item.status == .debating && !item.pledgedHomes.allSatisfy({
                state.homes.account(for: $0.key)?.home == $0.value
            }) { return false }
            if item.status.active, let worker = item.workers.first, line.person(worker.id)?.trade != item.kind.trade { return false }
            if let requested = item.requested {
                guard requested > item.opened, requested <= item.updated else { return false }
                if let donor = item.request {
                    guard item.status == .debating, item.contributors.contains(donor),
                          donor != item.leader, item.earliestDay == nil else { return false }
                }
                if let day = item.earliestDay {
                    guard day >= item.laterDay(at: requested), day <= item.laterDay(at: item.updated),
                          item.authorised.map({ VillageDate(ticks: $0).day >= day }) != false else { return false }
                }
            } else if item.request != nil || item.earliestDay != nil { return false }
            if item.reimbursed != nil && (item.reimbursed != true || !item.repair || item.authorised == nil) { return false }
            if item.authorised != nil {
                guard item.inspected != nil, item.contributors.count == (item.repair ? 1 : 2),
                      let site = state.places.sites.first(where: { $0.kind == item.kind }), site.street == item.street
                else { return false }
                if item.status == .approved {
                    guard site.supplies == (item.repair ? 1 : 3) - item.shifts,
                          item.repair ? site.wear >= 2 : site.progress == item.shifts else { return false }
                } else if item.shifts != (item.repair ? 1 : 3) || !site.built { return false }
            }
        }
        for event in events {
            guard event.id > 0, event.id / 8 < next,
                  event.id % 8 == PlaceKind.allCases.firstIndex(of: event.kind),
                  event.tick > 0, event.tick <= state.elapsed, known(event.actor),
                  (event.tally?.utf8.count ?? 0) < 64,
                  event.action.utf8.count <= 100, event.note.utf8.count <= 384,
                  event.partner.map({ (0..<line.nextID).contains($0) && $0 != event.actor.id }) != false else { return false }
            if let choice = event.choice {
                guard let version = event.revision, (0...event.tick).contains(version),
                      event.hasModel ? LanguageReading.models.contains(event.source) : event.source == "Neighbours",
                      event.options.contains(choice.label), event.options.contains(CollectiveChoice.wait.label),
                      event.options.count >= 2, Set(event.options).count == event.options.count,
                      Set(event.options).isSubset(of: Set(CollectiveChoice.allCases.map(\.label))) else { return false }
            } else if event.source != "Village" || !event.options.isEmpty || event.revision != nil { return false }
        }
        guard let call else { return true }
        guard let item = projects.first(where: { $0.id == call.id }) else { return false }
        return call.kind == item.kind && call.street == item.street && item.status == .debating &&
            call.start == state.elapsed / NeighbourShift.duration * NeighbourShift.duration &&
            (7...17).contains(state.date.hour) && state.life.appointment?.occasion == .visit &&
            state.life.appointment?.street == call.street && state.life.appointment?.cast == call.cast &&
            (2...3).contains(call.cast.count) && Set(call.dissenters).isSubset(of: Set(call.cast)) &&
            Set(call.dissenters).count == call.dissenters.count && state.stories.current == nil &&
            state.post.call == nil && state.places.call == nil
    }
}
