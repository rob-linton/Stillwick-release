struct VillageMinds: Equatable, Codable {
    var residents = [ResidentMind]()
    var changes = [MindChange]()

    init() {}

    init(lineage: Lineage, seed: UInt64) {
        residents = lineage.people.map { ResidentMind($0, day: lineage.day, seed: seed) }
    }

    func mind(_ id: Int) -> ResidentMind? { residents.first { $0.person == id } }
}

extension VillageMinds {
    /// One call after the owner and its projections have settled the
    /// same half hour. All handles here are immutable except the minds.
    mutating func advance(at tick: Int, life: VillageLife, town: Neighbourhood, homes: HouseholdEconomy,
                          stories: VillageStories, post: PostOffice, places: VillagePlaces, seed: UInt64) {
        let line = life.lineage
        let clock = VillageDate(ticks: tick)
        if clock.hour == 0 && clock.minute == 0 { reconcile(line, seed: seed, tick: tick) }
        for row in post.log.reversed() {
            guard row.tick == tick else { break }
            guard let goal = post.goals.first(where: { $0.id == row.goal }) else { continue }
            if row.step == .abandoned || row.step == .finished,
               let owner = residents.firstIndex(where: { $0.person == goal.owner }) {
                residents[owner].practice.finish(goal.kind, succeeded: row.step == .finished)
            }
            switch row.step {
            case .chose: observe(goal.owner, .promise, goal.partner, line.day, tick)
            case .abandoned: observe(goal.owner, .setback, goal.partner, line.day, tick)
            case .finished:
                observe(goal.owner, .fulfilled, goal.partner, line.day, tick, purpose: goal.kind.mindAim)
                observe(goal.partner, .fulfilled, goal.owner, line.day, tick, purpose: goal.kind.partnerAim)
            default: break
            }
        }
        guard clock.minute == 30 else { return }
        if clock.hour == 6 {
            for account in homes.accounts where account.need > 0 {
                for member in account.members { observe(member, .shortage, nil, line.day, tick) }
            }
        }
        if clock.hour == 23 {
            for i in residents.indices {
                guard let home = homes.account(for: residents[i].person) else { continue }
                let update = residents[i].reflect(day: line.day, tick: tick, home: home, plans: post.goals)
                if let update { record(update) }
            }
        }
        for booking in town.bookings where !booking.waiting {
            let call = booking.call
            guard let guest = line.holder(call.traveller.role)?.id else { continue }
            switch call {
            case .giftLoaf, .provision, .visit, .watchOven:
                guard let host = line.holder(call.host?.role ?? .baker)?.id else { continue }
                let gift = call.task == .deliver
                let shared: MindExperience = call == .watchOven ? .lesson : .company
                observe(guest, gift ? .gave : shared, host, line.day, tick)
                observe(host, gift ? .received : shared, guest, line.day, tick)
            default: break
            }
        }
        guard let call = life.appointment, let first = call.cast.first else { return }
        if let place = places.call, place.start + NeighbourShift.midpoint == tick {
            for id in call.cast {
                let companion = call.cast.first { $0 != id }
                let purpose: MindAim
                switch place.action {
                case .visit, .celebrate: purpose = .connect
                default: purpose = .create
                }
                observe(id, .place, companion, line.day, tick, site: place.site, purpose: purpose)
            }
        } else if let story = stories.current {
            // Only a settled transfer counts. A feast has one actual recipient.
            guard story.tick == tick && stories.history.last == story else { return }
            for id in story.cast.dropFirst() {
                let gift = (story.kind.transfers || story.kind == .comfort) && id == story.cast[1]
                let shared: MindExperience = story.kind == .rivalry ? .rivalry : .company
                observe(first, gift ? .gave : shared, id, line.day, tick)
                observe(id, gift ? .received : shared, first, line.day, tick)
            }
        } else if post.call?.action != .visit {
            for id in call.cast.dropFirst() {
                let shared: MindExperience = call.occasion == .lesson ? .lesson : .company
                observe(first, call.occasion == .help ? .gave : shared, id, line.day, tick)
                observe(id, call.occasion == .help ? .received : shared, first, line.day, tick)
            }
        }
    }

    private mutating func reconcile(_ line: Lineage, seed: UInt64, tick: Int) {
        residents = line.people.map { person in
            var profile = mind(person.id) ?? ResidentMind(person, day: line.day, seed: seed)
            profile.beliefs.removeAll { line.person($0.other) == nil }
            if let target = profile.intention.target, line.person(target) == nil { profile.intention.target = nil }
            return profile
        }
        for service in line.mourning where line.events.contains(where: { $0.id == service.cause }) {
            for id in service.guests { observe(id, .loss, service.deceased.id, line.day, tick) }
        }
    }

    private mutating func observe(_ id: Int, _ kind: MindExperience, _ other: Int?, _ day: Int, _ tick: Int,
                                  site: Int? = nil, purpose: MindAim? = nil) {
        guard id != other, let i = residents.firstIndex(where: { $0.person == id }) else { return }
        let grief = kind == .loss
        let before = grief ? residents[i].emotions.grief : residents[i].emotions.worry
        if let change = residents[i].observe(kind, with: other, day: day, tick: tick, site: site, purpose: purpose) {
            record(change)
        } else if grief || kind == .shortage {
            let after = grief ? residents[i].emotions.grief : residents[i].emotions.worry
            if before != after {
                record(MindChange(tick: tick, person: id, other: nil, kind: grief ? .grief : .worry,
                                  before: before, after: after))
            }
        }
    }

    /// Show one measured revision per tick. This prevents a full night
    /// of reflection from evicting every earlier decision at once.
    private mutating func record(_ change: MindChange) {
        if let last = changes.last, last.tick == change.tick {
            let previous = last.kind == .intention ? 101 : abs(last.after - last.before)
            let current = change.kind == .intention ? 101 : abs(change.after - change.before)
            guard current > previous else { return }
            changes.removeLast()
        }
        if changes.count == 8 { changes.removeFirst() }
        changes.append(change)
    }
}
