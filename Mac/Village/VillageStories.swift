/// One shared appointment, committed at half past. Drawing it again never
/// gives away a second portion, advances the calendar or invents a memory.
struct VillageStories: Codable, Equatable {
    static let capacity = 32
    private(set) var history = [StoryEvent]()
    private(set) var current: StoryEvent?
    var pending: StoryChoice?

    mutating func open(at tick: Int, life: inout VillageLife, town: Neighbourhood, homes: HouseholdEconomy) {
        current = nil
        defer { pending = nil }
        let date = VillageDate(ticks: tick)
        guard StoryPlan.hours.contains(date.hour), !town.district.visible.isEmpty else { return }
        let plan = StoryPlan(life: life, town: town, homes: homes, recent: history, tick: tick)
        let learned = pending.flatMap { plan.accepts($0, revision: town.revision - 1) ? $0.proposal : nil }
        guard let visit = learned ?? plan.fallback else { return }
        let streets = town.district.visible
        let slot = (date.day + StoryPlan.hours.firstIndex(of: date.hour)!) % streets.count
        let street = streets[slot]
        life.appointment = FamilyCall(street: street, occasion: visit.kind.occasion, cast: visit.cast)
        current = StoryEvent(id: (history.last?.id ?? 0) + 1, day: life.lineage.day,
            tick: tick + NeighbourShift.midpoint, cast: visit.cast, kind: visit.kind,
            learned: learned != nil, cause: visit.cause, street: street)
    }

    mutating func reserve(_ agreement: SocialCommitment, at tick: Int, street: Visit, life: inout VillageLife) {
        life.appointment = FamilyCall(street: street, occasion: agreement.activity.occasion, cast: agreement.performers)
        current = StoryEvent(id: (history.last?.id ?? 0) + 1, day: life.lineage.day, tick: tick,
                             cast: agreement.performers, kind: agreement.activity, learned: true, cause: nil, street: street,
                             sponsor: agreement.helper == nil ? nil : agreement.actor,
                             agreedFee: agreement.helper == nil ? nil : agreement.fee)
    }

    mutating func complete(at tick: Int, homes: inout HouseholdEconomy) {
        guard let event = current, event.tick == tick, history.last?.id != event.id else { return }
        if event.kind.transfers {
            guard homes.give(from: event.cast[0], to: event.cast[1], tick: tick,
                             sponsor: event.sponsor, fee: event.agreedFee ?? 0) else { return }
        }
        history.append(event)
        if history.count > Self.capacity { history.removeFirst() }
    }
}
