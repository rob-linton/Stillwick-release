extension ResidentMind {
    /// One reflection per watched night. A Generations jump creates no
    /// extra memories, paydays or opportunities to accomplish anything.
    mutating func reflect(day: Int, tick: Int, home: HouseAccount, plans: [Ambition]) -> MindChange? {
        reflections += 1
        let today = memories.filter { $0.day == day }
        let company = today.contains { [.company, .lesson, .received, .gave, .fulfilled].contains($0.kind) }
        emotions.loneliness = min(100, max(0, emotions.loneliness + (company ? -7 : 3 + traits.sociability / 14)))
        emotions.joy += (50 - emotions.joy) / 4
        emotions.worry = max(0, emotions.worry - (home.portions >= home.members.count ? 10 : 2))
        emotions.grief = max(0, emotions.grief - 4)
        emotions.frustration = max(0, emotions.frustration - 4)
        emotions.satisfaction += (50 - emotions.satisfaction) / 5
        // Repeated exposure can change values, but an old run of good
        // fortune should not leave every lifetime score pinned at 100.
        if reflections.isMultiple(of: 4) {
            let baseline = MindValues(traits)
            values.security -= (values.security - baseline.security) / 5
            values.family -= (values.family - baseline.family) / 5
            values.friendship -= (values.friendship - baseline.friendship) / 5
            values.community -= (values.community - baseline.community) / 5
            values.mastery -= (values.mastery - baseline.mastery) / 5
        }
        for trace in today {
            switch trace.kind {
            case .shortage: values.security = min(100, values.security + 4)
            case .loss: values.family = min(100, values.family + 5)
            case .received, .gave: values.community = min(100, values.community + 2)
            case .company: values.friendship = min(100, values.friendship + 1)
            case .lesson, .fulfilled: values.mastery = min(100, values.mastery + 2)
            default: break
            }
        }
        let change = reconsider(day: day, tick: tick, home: home, plans: plans, today: today)
        for i in memories.indices where memories[i].day < day {
            let loss = memories[i].strength > 70 ? 2 : 6
            memories[i].strength -= loss
            memories[i].confidence -= loss / 2
        }
        memories.removeAll { $0.strength <= 0 || $0.confidence <= 0 }
        for i in beliefs.indices where beliefs[i].day < day { beliefs[i].confidence -= 3 }
        beliefs.removeAll { $0.confidence <= 0 }
        return change
    }

    private mutating func reconsider(day: Int, tick: Int, home: HouseAccount, plans: [Ambition],
                                     today: [MindMemory]) -> MindChange? {
        let old = intention
        let met = today.contains { memory in
            if let target = old.target, memory.other != target { return false }
            if let purpose = memory.purpose {
                // A solo stop is not progress toward a friendship.
                return purpose == old.kind && (purpose != .connect || memory.other != nil)
            }
            switch old.kind {
            case .provide: return false
            case .support: return memory.kind == .gave
            case .connect: return memory.kind == .company
            case .learn: return memory.kind == .lesson
            case .create: return false
            }
        }
        let progress = old.kind == .provide ? home.portions >= home.members.count : met
        intention.progress = min(100, old.progress + (progress ? 25 : 0))
        intention.stalled = progress ? 0 : old.stalled + 1
        if intention.progress > old.progress {
            return MindChange(tick: tick, person: person, other: nil, kind: .progress,
                              before: old.progress, after: intention.progress)
        }

        // Compare unmet personal needs, commitments and witnessed needs.
        // Give partial projects inertia. Shelve a repeatedly blocked plan.
        let urgent = home.portions < home.members.count
        let needy = beliefs.max { $0.need * $0.confidence < $1.need * $1.confidence }
        let friend = beliefs.max { $0.trust * $0.confidence < $1.trust * $1.confidence }
        let plan = plans.first { $0.owner == person && $0.status.active }
        var bids = [
            values.security + values.family / 3 + emotions.worry + (urgent ? 42 : 0),
            values.friendship + emotions.loneliness + emotions.grief / 2,
            values.mastery + traits.curiosity / 2,
            values.community + traits.generosity / 4 + max(0, (needy?.need ?? 50) - 50),
            values.mastery + traits.ambition / 2 + emotions.frustration / 5
        ]
        let prior = MindAim.allCases.firstIndex(of: old.kind)!
        if let plan {
            bids[MindAim.allCases.firstIndex(of: plan.kind.mindAim)!] += 45
        }
        bids[prior] += 24 + old.progress / 5 - min(100, intention.stalled * 10)
        // Selection uses expected benefits rather than a hard expiry,
        // except that a completed project must release its slot.
        if old.progress == 100 { bids[prior] = -1 }
        let best = bids.indices.max { bids[$0] < bids[$1] }!
        guard best != prior else { return nil }
        let kind = MindAim.allCases[best]
        let target: Int?
        switch kind {
        case .connect: target = friend?.other
        case .support: target = needy.flatMap { $0.need > 50 ? $0.other : nil }
        default: target = nil
        }
        intention = MindIntention(kind: kind, since: day, target: target)
        return MindChange(tick: tick, person: person, other: nil, kind: .intention, before: prior, after: best)
    }
}

extension AmbitionKind {
    var partnerAim: MindAim {
        switch self {
        case .learn: return .support
        case .teach: return .learn
        case .care: return .connect
        default: return mindAim
        }
    }

    var mindAim: MindAim {
        switch self {
        case .learn: return .learn
        case .teach, .care: return .support
        case .reunion: return .connect
        case .tackle, .bench, .garden, .concert: return .create
        }
    }
}
