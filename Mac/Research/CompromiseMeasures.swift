/// Record votes once per interval and follow the terms that were actually
/// adopted. A speaker's share of turns measures participation, not causation.
struct CompromiseMeasures: Codable, Equatable {
    var waits = 0, abstentions = 0, questions = 0, replies = 0
    var amendments = 0, accepted = 0, amendedTerms = 0, amendedGoals = 0
    var policyVotes = 0, contestedVotes = 0, contestedHours = 0.0
    var personal = 0, social = 0, institutional = 0, priorGeneration = 0
    var forecastSamples = 0, absoluteError = 0, stressCombinations = 0
    var trustSamples = 0, trustTotal = 0, gapTotal = 0, shortfallTotal = 0
    var largestSpeakingShare = 0.0, retainedLessons = 0
    var bySpeaker = [Int: Int]()

    mutating func observe(_ state: VillageState) {
        let c = state.council, since = state.elapsed - NeighbourShift.midpoint
        if let item = c.motion, !item.opponents.isEmpty {
            contestedHours += 0.5
        }
        for event in c.events.reversed() {
            if event.tick <= since { break }
            if event.kind == .answer { replies += 1 }
            guard let choice = event.choice else { continue }
            bySpeaker[event.actor.id, default: 0] += 1
            if choice == .wait { waits += 1 }
            if choice == .abstain { abstentions += 1 }
            if choice.question != nil { questions += 1 }
            if choice.condition != nil { amendments += 1 }
            if choice == .acceptTerms { accepted += 1 }
            if choice == .support || choice == .oppose {
                policyVotes += 1
                if choice == .oppose { contestedVotes += 1 }
            }
        }
        if let term = c.term, term.started > since, term.condition != nil { amendedTerms += 1 }
        if let review = c.reviews.last, review.tick > since {
            if review.term.condition != nil && review.success { amendedGoals += 1 }
            if let p = review.term.projection, p.samples == 144 {
                forecastSamples += 1
                absoluteError += abs(p.closed - p.proposed.closed)
            }
        }
        if let change = c.outlook?.changes.last, change.tick > since {
            switch change.source {
            case .personal: personal += 1
            case .social: social += 1
            case .institutional: institutional += 1
            }
        }
        if state.elapsed.isMultiple(of: SocialLedger.day) {
            let counts = bySpeaker.values
            largestSpeakingShare = Double(counts.max() ?? 0) / Double(max(1, counts.reduce(0, +)))
            retainedLessons = c.outlook?.archive.count ?? 0
            priorGeneration = c.outlook?.archive.filter { state.lineage.person($0.sponsor.id) == nil }.count ?? 0
            let money = state.homes.accounts.map(\.coins)
            gapTotal += (money.max() ?? 0) - (money.min() ?? 0)
            let ties = state.social.relationships
            if !ties.isEmpty {
                trustSamples += 1
                trustTotal += ties.reduce(0) { $0 + $1.trust } / ties.count
            }
        }
        if state.date.hour == 6 && state.date.minute == 30 {
            shortfallTotal += state.homes.accounts.filter { $0.need > 0 }.count
        }
        for row in state.reflections.reversed() {
            if row.tick <= since { break }
            stressCombinations += row.policyEvidence?.comparisons ?? 0
        }
    }
}
