extension VillagePlaces {
    func valid(_ state: VillageState) -> Bool {
        let line = state.lineage, today = state.date.day
        func known(_ p: PlacePerson) -> Bool {
            (0..<line.nextID).contains(p.id) && (0...255).contains(p.look) &&
                line.person(p.id).map { $0.appearance == p.look } != false
        }
        guard (0...state.elapsed).contains(settledThrough),
              settledThrough == 0 || settledThrough % 1800 == 900,
              sites.count <= PlaceKind.allCases.count, memories.count <= Self.capacity,
              Set(sites.map(\.kind)).count == sites.count else { return false }
        var previous = 0
        for (index, site) in sites.enumerated() {
            guard site.id == index, site.start > previous, site.start <= state.elapsed,
                  site.start.isMultiple(of: NeighbourShift.duration), (0...line.day).contains(site.day),
                  (0...3).contains(site.progress), (0...3).contains(site.wear),
                  (0...today).contains(site.age), (0...today).contains(site.conditionDay),
                  (0...today).contains(site.last), (0...today).contains(site.transfers),
                  (0...today).contains(site.repairs), (0...state.neighbourhood.revision).contains(site.visits),
                  site.built == (site.completed != nil), site.completed.map({ (site.day...line.day).contains($0) }) != false,
                  !site.lit || site.kind == .festival && site.built && site.last == today,
                  known(site.founder), let keeper = site.custodian, known(keeper), line.person(keeper.id) != nil,
                  (site.kind == .tree) == (site.dedication != nil), site.dedication.map(known) != false,
                  (site.transfers == 0) == (site.predecessor == nil), site.predecessor.map(known) != false,
                  site.contributors.count == 0 || site.contributors.count == 2,
                  Set(site.contributors.map(\.id)).count == site.contributors.count,
                  site.contributors.allSatisfy(known) else { return false }
            if let letter = site.letter {
                guard letter > 0, letter.isMultiple(of: 2), letter / 2 < state.post.next,
                      [.bench, .garden].contains(site.kind) else { return false }
            }
            let funded = !site.contributors.isEmpty || site.letter != nil
            if site.built {
                guard funded, (0...1).contains(site.supplies), site.conditionDay > 0 else { return false }
            } else {
                guard site.age == 0, site.wear == 0, site.conditionDay == 0, site.visits == 0, site.repairs == 0,
                      site.supplies == (funded ? 3 : 0) - site.progress, site.supplies >= 0 else { return false }
            }
            previous = site.start
        }
        var keys = Set<Int>()
        for m in memories {
            guard sites.indices.contains(m.site), line.person(m.person) != nil, (1...today).contains(m.last),
                  m.count > 0, m.count <= state.neighbourhood.revision, m.companion.map(known) != false,
                  m.companion?.id != m.person, keys.insert(m.person * 8 + m.site).inserted else { return false }
        }
        if let lastVisit {
            guard (1...today).contains(lastVisit.day), known(lastVisit.visitor),
                  sites.indices.contains(lastVisit.site), sites[lastVisit.site].built else { return false }
        }
        if let pending {
            guard pending.revision == state.neighbourhood.revision, pending.revision % 48 == 47,
                  let menu = PlaceMenu(self, line: line, lanes: state.neighbourhood.district.visible, date: state.date),
                  menu.options.indices.contains(pending.label), menu.options[pending.label].id == pending.site
            else { return false }
        }
        return validCall(state)
    }

    private func validCall(_ state: VillageState) -> Bool {
        guard let call else { return true }
        guard sites.indices.contains(call.site), (6...17).contains(state.date.hour),
              call.start == state.elapsed / 1800 * 1800, state.post.call == nil, state.stories.current == nil,
              let booking = state.life.appointment, booking.milestone == nil, booking.street == call.street,
              booking.occasion == (booking.cast.count == 2 ? .stroll : .work), let id = booking.cast.first,
              let actor = state.lineage.person(id) else { return false }
        let site = sites[call.site], settled = state.elapsed - call.start >= NeighbourShift.midpoint
        guard site.kind == call.kind, site.street == call.street, site.start <= call.start,
              (settledThrough == call.start + 900) == settled,
              !settled || site.last == state.date.day else { return false }
        if call.action == .celebrate { return site.kind == .festival && site.built && booking.cast.count == 2 }
        if call.action == .visit {
            return site.built && site.wear < 3 && site.kind != .festival && (booking.cast.count == 1 || site.kind == .bench)
        }
        guard booking.cast.count == 1, actor.trade == site.kind.trade, actor.stage(on: state.lineage.day).grown,
              settled || site.supplies > 0 else { return false }
        if let step = [PlaceAction.prepare, .build, .finish].firstIndex(of: call.action) {
            return site.progress == step + (settled ? 1 : 0)
        }
        return site.built && (call.action == .tend) == (site.kind == .tree || site.kind == .garden) &&
            (settled ? site.wear == 0 && site.repairs > 0 : site.wear >= 2)
    }
}
