extension ResidentMind {
    static let memoryLimit = 32
    static let beliefLimit = 23

    /// Every observation records a particular encounter, role and place.
    /// Revisiting it refreshes that trace. Low-salience, old traces go first.
    mutating func observe(_ kind: MindExperience, with other: Int?, day: Int, tick: Int,
                          site: Int? = nil, purpose: MindAim? = nil) -> MindChange? {
        if kind == .place, purpose == .connect, let site { practice.visit(site, together: other != nil) }
        let prior = memories.firstIndex {
            $0.kind == kind && $0.other == other && $0.site == site && $0.purpose == purpose
        }.map { memories.remove(at: $0) }
        let force = respond(to: kind)
        let strength = min(100, max(force, (prior?.strength ?? 0) + 12))
        let memory = MindMemory(kind: kind, other: other, day: day, tick: tick,
                                strength: strength, confidence: 100, count: min(999, (prior?.count ?? 0) + 1),
                                site: site, purpose: purpose)
        memories.append(memory)
        if memories.count > Self.memoryLimit {
            let weakest = memories.indices.min { memories[$0].strength < memories[$1].strength }!
            memories.remove(at: weakest)
        }
        guard let other, other != person else { return nil }
        let evidence: (cooperation: Int, need: Int?)
        switch kind {
        case .received: evidence = (98, 25)
        case .gave: evidence = (65, 85)
        case .rivalry: evidence = (12, nil)
        case .fulfilled: evidence = (94, nil)
        case .lesson: evidence = (82, nil)
        case .company, .place: evidence = (70, nil)
        case .loss, .promise, .setback, .shortage:
            // A private plan or a missed opportunity proves nothing
            // about the behaviour of the absent party.
            return nil
        }
        return updateBelief(about: other, cooperation: evidence.cooperation, need: evidence.need, day: day, tick: tick)
    }

    /// Delta learning with less gain when confidence is high. Evidence
    /// for someone's needs comes only from offering or accepting help.
    private mutating func updateBelief(about other: Int, cooperation: Int, need: Int?,
                                      day: Int, tick: Int) -> MindChange? {
        let previous = beliefs.firstIndex { $0.other == other }.map { beliefs.remove(at: $0) }
            ?? MindBelief(other: other, day: day)
        var estimate = previous
        estimate.day = day
        estimate.count = min(999, previous.count + 1)
        estimate.error = cooperation - previous.trust
        let gain = 48 - previous.confidence / 3
        estimate.trust += estimate.error * gain / 100
        if let need { estimate.need += (need - estimate.need) * gain / 100 }
        let surprise = abs(estimate.error)
        estimate.confidence = min(100, max(5, previous.confidence + 24 - surprise / 2))
        if beliefs.count >= Self.beliefLimit {
            let weakest = beliefs.indices.min { beliefs[$0].confidence < beliefs[$1].confidence }!
            beliefs.remove(at: weakest)
        }
        beliefs.append(estimate)
        let changes: [(MindChangeKind, Int, Int)] = [
            (.trust, previous.trust, estimate.trust), (.need, previous.need, estimate.need),
            (.confidence, previous.confidence, estimate.confidence)
        ]
        // Prefer a material revision over a routine rise in familiarity.
        guard let change = changes.first(where: { abs($1 - $2) >= 3 }) else { return nil }
        return MindChange(tick: tick, person: person, other: other, kind: change.0, before: change.1, after: change.2)
    }

    /// The affective response also sets the initial salience of a memory.
    private mutating func respond(to experience: MindExperience) -> Int {
        switch experience {
        case .received:
            emotions.worry = max(0, emotions.worry - 14)
            emotions.joy = min(100, emotions.joy + 10)
            return 65 + traits.loyalty / 4
        case .gave:
            emotions.satisfaction = min(100, emotions.satisfaction + traits.generosity / 5)
            return 48 + traits.generosity / 4
        case .place:
            emotions.joy = min(100, emotions.joy + traits.curiosity / 12)
            return 35 + traits.curiosity / 4
        case .company:
            emotions.loneliness = max(0, emotions.loneliness - 24)
            emotions.joy = min(100, emotions.joy + traits.sociability / 10)
            return 20 + traits.sociability / 5
        case .rivalry, .setback:
            emotions.frustration = min(100, emotions.frustration + 18)
            emotions.joy = max(0, emotions.joy - 12)
            return 58 + traits.caution / 5
        case .promise: return 60
        case .fulfilled, .lesson:
            emotions.satisfaction = min(100, emotions.satisfaction + 13)
            emotions.frustration = max(0, emotions.frustration - 20)
            return 48 + traits.ambition / 4
        case .loss:
            emotions.grief = min(100, emotions.grief + 60 + traits.loyalty / 3)
            emotions.joy = max(0, emotions.joy - 35)
            return 100
        case .shortage:
            emotions.worry = min(100, emotions.worry + 18 + traits.caution / 6)
            return 65 + traits.caution / 4
        }
    }
}
