/// Immediate incentives and the seasonal consequences use the same values.
/// Motives are modest logit adjustments around a neutral starting point.
extension ResidentMind {
    private func priority(_ aim: MindAim) -> Double {
        let score: Int
        switch aim {
        case .provide: score = values.security + values.family
        case .connect: score = values.friendship + traits.sociability
        case .support: score = values.community + traits.generosity
        case .learn: score = values.mastery + traits.curiosity
        case .create: score = values.mastery + traits.ambition
        }
        return Double(score) / 200
    }

    func motive(for action: MindChoice.Opportunity, confidence: Double) -> Double {
        let mood: Double
        switch action.aim {
        case .provide: mood = Double(emotions.worry) / 200
        case .connect:
            let company = Double(emotions.loneliness) / 180
            let comfort = Double(emotions.grief) / 200 * confidence
            mood = action.rivalry ? Double(emotions.frustration) / 250 : company + comfort
        case .support: mood = Double(emotions.joy - emotions.worry) / 260
        case .learn: mood = Double(emotions.frustration) / 240
        case .create: mood = Double(emotions.satisfaction - emotions.frustration) / 240
        }
        var inclination = 0.85 * (priority(action.aim) - 0.5) + mood
        if action.other != nil {
            let explore = Double(traits.curiosity - traits.caution) / 300
            inclination += explore * (1 - confidence)
        }
        if let place = action.place {
            inclination += place.childhood * Double(values.family) / 300
            inclination += place.company * Double(emotions.grief) / 200
            inclination += (1 - place.familiar) * Double(traits.curiosity) / 300
        }
        if intention.kind == action.aim && intention.progress < 100 {
            let persistence = 1 / (1 + 0.2 * Double(intention.stalled))
            let alignment = intention.target == nil || intention.target == action.other
            inclination += (alignment ? 0.55 : 0.15) * persistence
        }
        return inclination
    }

    func recall(for action: MindChoice.Opportunity) -> Double {
        var value = 0.0
        for memory in memories {
            let weight = Double(memory.strength * memory.confidence) / 10_000
            if let site = action.site, memory.site == site, memory.kind == .place {
                value += 0.4 * weight
            }
            guard let other = action.other, memory.other == other else { continue }
            switch memory.kind {
            case .received:
                value += Double(traits.loyalty) / 100 * (action.aim == .support ? 0.9 : 0.45) * weight
            case .promise: value += 0.60 * weight
            case .fulfilled, .company: value += 0.25 * weight
            case .lesson: value += (action.aim == .learn ? 0.65 : 0.20) * weight
            case .setback, .rivalry: value += (action.rivalry ? 0.25 : -0.55) * weight
            default: break
            }
        }
        return min(0.85, max(-0.85, value))
    }

    func consider(_ action: MindChoice.Opportunity, home: HouseAccount, day: Int,
                  view: MindChoice.Estimate) -> Double {
        let continuing = intention.progress < 100 && intention.kind == action.aim &&
            (intention.target == nil || intention.target == action.other)
        let cushion = max(0, home.coins + home.portions - home.members.count - home.suppers)
        let reserve = min(1, Double(cushion) / Double(max(1, 2 * home.members.count)))
        let cost = Double(action.price + (action.portion ? 1 : 0)) / Double(max(1, cushion))
        func project(_ aim: MindAim, _ progress: Int, _ partner: Int?, _ trust: Double,
                     _ expense: Double) -> Double {
            let policy = MindStrategy(aim: aim, priority: priority(aim),
                                      cooperation: partner == nil ? 0.85 : 0.25 + 0.70 * trust,
                                      caution: Double(traits.caution) / 100)
            return policy.project(day: day, progress: progress, reserve: reserve, cost: min(1, expense)).advantage
        }
        let progress = continuing ? intention.progress : 0
        var gain = project(action.aim, progress, action.other, view.trust, cost)
        if !continuing, intention.progress < 100 {
            // A competing action forgoes one opportunity to make progress.
            let peer = intention.target
            let current = MindChoice.Estimate(peer.flatMap { belief(about: $0) })
            gain -= max(0, project(intention.kind, intention.progress, peer, current.trust, 0))
        }
        return gain
    }
}
