extension PostOffice {
    /// One sorted bag can be on its way. Freeze the route at takeoff. An
    /// unplugged display cannot reroute a pilot halfway across a seam.
    mutating func fly(_ tick: Int, line: Lineage, town: Neighbourhood, allowDeparture: Bool) {
        if let previous = flight, let j = letters.firstIndex(where: { $0.id == previous.letter }) {
            let bag = letters[j]
            letters[j].phase = .delivered
            note(.delivered, bag.goal, bag.recipient, line.day, tick, bag.id, previous.route.last)
            flight = nil
        }
        let hour = VillageDate(ticks: tick).hour
        guard allowDeparture, (7...18).contains(hour), hour != 16 || !line.events.contains(where: { $0.kind == .departure }),
              let j = letters.firstIndex(where: { $0.phase == .sorted }),
              let worker = letters[j].carrier else { return }
        let bag = letters[j]
        var streets = [Visit.west, .market, .east].filter(town.district.visible.contains)
        guard let first = streets.first else { return }
        if bag.origin == streets.last || (bag.origin != first && bag.id.isMultiple(of: 2)) { streets.reverse() }
        letters[j].phase = .flying
        letters[j].route = streets
        flight = MailFlight(letter: bag.id, start: tick, route: streets, cargo: bag.cargo, day: line.day)
        note(.departed, bag.goal, worker, line.day, tick, bag.id, streets[0])
    }

    /// A sealed note and the corresponding visit have the same goal. IDs
    /// are permanent, including after earlier correspondence is archived.
    mutating func settle(_ time: Int, life: inout VillageLife, homes: inout HouseholdEconomy,
                         street: inout Neighbourhood) {
        guard let call, call.tick == time, log.last?.tick != time, let target = call.goal,
              let i = goals.firstIndex(where: { $0.id == target }), goals[i].status.active,
              let booking = life.appointment, let actor = booking.cast.first else { return }
        let day = life.lineage.day, goal = goals[i], lane = booking.street
        switch call.action {
        case .write, .reply:
            let reply = call.action == .reply
            let id = 2 * goal.id - (reply ? 0 : 1)
            guard !letters.contains(where: { $0.id == id }) else { return }
            if !reply && goal.cost > 0 { note(.saved, goal.id, goal.owner, day, time) }
            let cargo = reply && [.bench,.tackle,.garden].contains(goal.kind)
            let item = Letter(id: id, goal: target, sender: actor, recipient: reply ? goal.owner : goal.partner,
                              day: day, start: time, replyTo: reply ? call.letter : nil, cargo: cargo, origin: lane)
            letters.append(item)
            goals[i].status = .waiting
            note(reply ? .replied : .wrote, target, actor, day, time, id, lane)
        case .post, .sort, .read:
            guard let j = letters.firstIndex(where: { $0.id == call.letter }) else { return }
            switch call.action {
            case .post:
                letters[j].phase = .posted
                letters[j].origin = lane
                note(.posted, target, actor, day, time, call.letter, lane)
            case .sort:
                letters[j].carrier = actor
                letters[j].phase = .sorted
                note(.sorted, target, actor, day, time, call.letter, lane)
            default:
                letters[j].phase = .read
                goals[i].status = .answered
                note(.read, target, actor, day, time, call.letter, lane)
            }
        case .visit:
            guard canPay(goal, homes), let purse = homes.index(goal.owner) else { return }
            note(.visited, target, actor, day, time, call.letter, lane)
            if goal.cost > 0 { homes.spend(goal.cost, at: purse) }
            if goal.kind == .tackle, life.lineage.holder(.fisher)?.id == goal.owner {
                street.replaceTackle()
            }
            life.followThrough(goal)
            goals[i].status = .fulfilled
            note(.finished, target, goal.owner, day, time, call.letter, lane)
        default: break
        }
    }
}
