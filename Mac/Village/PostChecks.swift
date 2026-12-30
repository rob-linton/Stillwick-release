/// Decode before rendering. Bound each collection before walking its links.
/// An incomplete row must never silently restart a trip or spend twice.
extension PostOffice {
    func valid(_ state: VillageState) -> Bool {
        let line = state.lineage, tick = state.elapsed
        if let priorShift {
            guard priorShift == tick / 1800, state.date.hour == 18, state.life.leave(at: 18, continuing: true) != nil, next == 1 else { return false }
        }
        guard (1...24_000_000).contains(next), goals.count == min(10, next-1),
              goals.count <= 10, letters.count <= 20, log.count <= 60,
              goals.filter({ $0.status.active }).count <= 3,
              Set(letters.map(\.id)).count == letters.count else { return false }
        var previous = 0
        var owners = Set<Int>()
        for g in goals {
            guard g.id > previous, g.id < next, g.owner != g.partner,
                  (0..<line.nextID).contains(g.owner), (0..<line.nextID).contains(g.partner),
                  (0...line.day).contains(g.day), (0...tick).contains(g.start),
                  g.start % (48 * NeighbourShift.midpoint) == NeighbourShift.duration,
                  (0...9).contains(g.attempts) else { return false }
            if g.status.active {
                guard line.person(g.owner) != nil, line.person(g.partner) != nil,
                      owners.insert(g.owner).inserted else { return false }
            }
            previous = g.id
            let thread = letters.filter { $0.goal == g.id }
            guard thread.count <= 2 else { return false }
            switch g.status {
            case .planned: guard thread.isEmpty else { return false }
            case .waiting: guard let last = thread.last, last.phase != .read, last.phase != .returned else { return false }
            case .answered, .fulfilled: guard thread.last?.phase == .read else { return false }
            case .abandoned: guard thread.allSatisfy({ $0.phase == .returned || $0.phase == .read }) else { return false }
            }
        }
        guard next == 1 || previous == next-1 else { return false }
        previous = 0
        for mail in letters {
            guard mail.start > previous, mail.start <= tick, mail.start % 1800 == 900,
                  let plan = goals.first(where: { $0.id == mail.goal }),
                  plan.start <= mail.start, (plan.day...line.day).contains(mail.day),
                  check(mail, plan, line.nextID) else { return false }
            previous = mail.start
        }
        previous = 0
        var completed = Set<Int>(), progress = [Int: MailPhase]()
        for e in log {
            guard e.tick >= previous, e.tick <= tick, e.tick.isMultiple(of: NeighbourShift.midpoint),
                  let g = goals.first(where: { $0.id == e.goal }), g.start <= e.tick,
                  (g.day...line.day).contains(e.day), (0..<line.nextID).contains(e.person),
                  !completed.contains(g.id) else { return false }
            if let id = e.letter {
                guard let item = letters.first(where: { $0.id == id }), item.goal == g.id,
                      item.start <= e.tick, e.street != nil else { return false }
                if let phase = e.step.phase {
                    if let prior = progress[id], phase.preceding != prior { return false }
                    progress[id] = phase
                }
                switch e.step {
                case .wrote,.replied,.posted: guard item.sender == e.person else { return false }
                case .sorted,.departed: guard item.carrier == e.person else { return false }
                case .delivered,.read: guard item.recipient == e.person else { return false }
                case .finished,.visited: break
                default: return false
                }
            } else {
                guard [.chose,.saved,.deferred,.abandoned].contains(e.step), e.person == g.owner else { return false }
            }
            if e.step == .finished || e.step == .abandoned {
                guard g.status == (e.step == .finished ? .fulfilled : .abandoned) else { return false }
                completed.insert(g.id)
            }
            previous = e.tick
        }
        for mail in letters where mail.phase != .returned {
            if let last = progress[mail.id], last != mail.phase { return false }
        }
        if let flight {
            guard state.stories.current?.kind != .traveller, flight.start == tick / 1800 * 1800, flight.day == line.day,
                  let item = letters.first(where: { $0.id == flight.letter }),
                  item.phase == .flying, item.route == flight.route, item.cargo == flight.cargo,
                  Set(item.route) == Set(state.neighbourhood.district.visible) else { return false }
        }
        if let pending {
            guard pending.revision == state.neighbourhood.revision, (0..<4).contains(pending.label), state.date.hour == 6,
                  state.date.minute >= 30, GoalChoice.read(pending.signal) == pending else { return false }
            let menu = GoalMenu(day: state.date.day, line: line, homes: state.homes, post: self, stories: state.stories)
            guard menu.offers.count >= 2, menu.offers.indices.contains(pending.label) else { return false }
        }
        return validCall(state)
    }

    private func check(_ item: Letter, _ g: Ambition, _ limit: Int) -> Bool {
        let reply = item.replyTo != nil
        guard item.sender == (reply ? g.partner : g.owner), item.recipient == (reply ? g.owner : g.partner),
              item.id == g.id * 2 - (reply ? 0 : 1),
              item.cargo == (reply && [.garden,.bench,.tackle].contains(g.kind)) else { return false }
        if let first = item.replyTo {
            guard first == item.id - 1, letters.contains(where: {
                $0.id == first && $0.start < item.start && $0.phase == .read
            }) else { return false }
        }
        if let carrier = item.carrier, !(0..<limit).contains(carrier) { return false }
        let path = [Visit.west,.market,.east].filter(item.route.contains)
        guard path == item.route || Array(path.reversed()) == item.route else { return false }
        switch item.phase {
        case .written,.posted: return item.route.isEmpty && item.carrier == nil
        case .sorted: return item.route.isEmpty && item.carrier != nil
        case .flying,.delivered,.read:
            return !item.route.isEmpty && item.carrier != nil && (item.phase != .flying || item.id == flight?.letter)
        case .returned: return g.status == .abandoned
        }
    }
}
