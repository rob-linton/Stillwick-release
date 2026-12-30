/// Reserve real off-duty people after ceremonies, lessons, visits and market
/// bookings. A job or scenery never gets a private timer of its own.
extension PostOffice {
    mutating func open(_ tick: Int, life: inout VillageLife, town: Neighbourhood,
                       homes: HouseholdEconomy, stories: VillageStories) {
        priorShift = nil
        call = nil
        let date = VillageDate(ticks: tick), hour = date.hour, line = life.lineage
        if hour == 0 { morning(tick, line: line, homes: homes) }
        if hour == 7 { dawn(tick, line: line, homes: homes, stories: stories) }
        fly(tick, line: line, town: town, allowDeparture: stories.current?.kind != .traveller)
        let streets = town.district.visible
        guard !streets.isEmpty, (6...18).contains(hour), stories.current == nil,
              life.appointment?.milestone == nil, life.appointment?.occasion != .lesson else { return }
        let free = line.people.filter {
            $0.trade != .smith && $0.trade != .apprentice &&
                !($0.trade == .carpenter && (town.trade?.pins == 1 || (hour == 17 && town.trade?.needsBoard == true))) &&
                life.available($0, in: town)
        }
        guard !free.isEmpty else { return }
        let home = streets[(date.day + hour) % streets.count]
        func available(_ id: Int) -> Bool { free.contains { $0.id == id } }
        // Some shifts stay open for the ordinary rota, even with a backlog.
        var job: PostAssignment?
        if hour != 6 && (hour != 17 || date.day.isMultiple(of: 2)) {
            for goal in goals where goal.status.active {
                guard let assignment = nextJob(goal, line: line, homes: homes, at: tick),
                      assignment.people.allSatisfy(available) else { continue }
                job = assignment
                break
            }
        }
        if job == nil, let air = flight {
            let viewers = free.filter { $0.curiosity > 4 }
            if !viewers.isEmpty {
                job = PostAssignment(.look, [viewers[air.letter % viewers.count].id], street: air.route.first)
            }
        }
        if job == nil { job = ordinary(free, line: line, date: date) }
        guard let job else { return }
        let lane = job.street.flatMap { streets.contains($0) ? $0 : nil } ?? home
        life.appointment = FamilyCall(street: lane, occasion: job.people.count == 2 ? .stroll : .work, cast: job.people)
        call = PostCall(action: job.action, goal: job.goal, letter: job.letter, tick: tick + NeighbourShift.midpoint)
    }

    private func nextJob(_ g: Ambition, line: Lineage, homes: HouseholdEconomy, at tick: Int) -> PostAssignment? {
        let date = VillageDate(ticks: tick)
        let today = date.day
        guard let item = letters.last(where: { $0.goal == g.id }) else {
            return canPay(g, homes) ? PostAssignment(.write, [g.owner], g.id) : nil
        }
        switch item.phase {
        case .written: return PostAssignment(.post, [item.sender], g.id, item.id, street: item.origin)
        case .posted:
            guard let carrier = line.holder(.post) else { return nil }
            return PostAssignment(.sort, [carrier.id], g.id, item.id, street: item.origin)
        case .delivered:
            return PostAssignment(.read, [item.recipient], g.id, item.id, street: item.route.last)
        case .read:
            if item.replyTo == nil, let peer = line.person(g.partner), wantsReply(g, answer: peer) {
                return PostAssignment(.reply, [g.partner], g.id, item.id, street: item.route.last)
            }
            // The family may need its last credit to cover the next meal.
            // Never quote a purchase across a change in meal reserves.
            guard today > VillageDate(ticks: g.start).day, canPay(g, homes),
                  g.cost == 0 || (date.hour != 7 && date.hour != 19) else { return nil }
            let pair = g.kind == .care || g.kind == .teach ? [g.owner, g.partner] : [g.partner, g.owner]
            return PostAssignment(.visit, pair, g.id, item.id, street: item.route.last)
        default: return nil
        }
    }
}

struct PostAssignment {
    let action: PostAction
    let people: [Int]
    let goal, letter: Int?
    let street: Visit?
    init(_ action: PostAction, _ people: [Int], _ goal: Int? = nil, _ letter: Int? = nil, street: Visit? = nil) {
        self.action = action; self.people = people; self.goal = goal; self.letter = letter; self.street = street
    }
}
