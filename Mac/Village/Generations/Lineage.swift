/// The live cohort and near-term appointments. The owner's transaction
/// archives older events. A projection needs only the latest interval.
struct Lineage: Codable, Equatable {
    var people = [Villager]()
    var events = [LifeEvent]()
    var day = 0
    var lastEvent = 0
    var nextID = 0
    var exported = 0
    var bonds = [LifeBond]()
    var proposal: Proposal?
    var arrival: FamilyPlan?
    var mourning = [Memorial]()
    var random: UInt64

    init(seed: UInt64) {
        random = seed ^ 0xc17a739983ed334b
        populate()
    }

    func person(_ id: Int) -> Villager? { people.first { $0.id == id } }
    func holder(_ trade: LifeTrade) -> Villager? { people.first { $0.trade == trade } }
    func index(_ id: Int) -> Int? { people.firstIndex { $0.id == id } }

    mutating func draw(_ count: Int) -> Int {
        random = random &* 6364136223846793005 &+ 1442695040888963407
        return Int(random >> 32) % count
    }

    /// A watched season ends at the first dated commitment. The next
    /// seasonal boundary remains anchored to the same calendar.
    var nextMilestone: Int {
        var next = day - day%90 + 90
        if day < 3 { next = day+1 }
        if let wedding = proposal { next = min(next, wedding.due) }
        if let family = arrival { next = min(next, family.due) }
        if let funeral = mourning.first { next = min(next, funeral.due) }
        for person in people {
            next = min(next, person.lastDay)
            // Only coming of age changes care and eligibility immediately.
            if person.guardian != nil { next = min(next, person.birth + 18*360) }
        }
        return next
    }

    mutating func advance(to target: Int) {
        guard target > day else { return }
        events.removeAll(keepingCapacity: true)
        while day < target {
            let due = nextMilestone
            day = min(target, due)
            publishLessons()
            guard day == due else { break }
            resolve()
        }
    }

    private mutating func resolve() {
        let season = day.isMultiple(of: 90)
        comeOfAge()
        for resident in people where resident.lastDay == day {
            loss(of: resident)
        }
        attendFuneral()
        celebrateWedding()
        receiveChild()
        if season || holder(.child) == nil { offerTravel() }
        if season || day <= 3 {
            if season { renewTies() }
            workshopLessons()
            introductions()
            considerCourtship()
            considerChild()
        }
        passShops()
        fillRoles()
    }
}
