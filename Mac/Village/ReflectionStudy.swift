extension VillageCouncil {
    /// Settle on the shared clock after the council and projects, never on
    /// an animation callback or on an imagined path. No backdated opinions.
    mutating func studyOutcomes(at tick: Int, in state: VillageState) {
        var book = research ?? ResearchLedger()
        let date = VillageDate(ticks: tick)
        if mode.usesReflection && (research == nil || date.hour == 0 && date.minute == 0) {
            book.people = state.lineage.people.map {
                book.profile($0.id) ?? ResearchProfile(resident: PlacePerson($0))
            }
        }
        if let active = term, active.started == tick, mode.usesReflection {
            book.predict(active, in: self)
        }
        if let review = reviews.last, review.tick == tick {
            book.assess(review, at: tick, in: self)
        }
        if mode.usesAlternatives || mode.usesReflection {
            book.measure(outlook?.forecasts ?? [], tick: tick)
        }
        if mode.usesArchive, date.hour == 11, date.minute == 30 {
            book.rediscover(tick, in: state, outlook: &outlook)
        }
        research = book
    }
}

extension ResearchLedger {
    mutating func predict(_ law: CouncilTerm, in council: VillageCouncil) {
        term = law.id
        let previous = council.reviews.last {
            $0.term.policy == law.policy && VillageDate(ticks: $0.tick).day >= $0.term.reviewDay
        }
        let demand = council.recent(\.failures) + council.recent(\.shortages)
        estimates = (law.supporters + law.opponents).compactMap { actor in
            guard let p = profile(actor.id) else { return nil }
            let voted = law.supporters.contains(actor)
            let evidence = previous.map { $0.success ? 8 : -8 } ?? 0
            let view = council.opinion(of: actor.id, policy: law.policy)
            let score = evidence + view + (voted ? 5 : -5) - min(12, demand)
            return TargetEstimate(resident: actor, supported: voted, expected: score >= 0, confidence: p.confidence)
        }
    }

    mutating func assess(_ report: CouncilReview, at tick: Int, in council: VillageCouncil) {
        let law = report.term
        let early = VillageDate(ticks: tick).day < law.reviewDay
        if council.mode.usesArchive {
            let days = council.history.suffix(law.condition?.days ?? 3)
            func sum(_ path: KeyPath<CouncilDay, Int>) -> Int { early ? 0 : days.reduce(0) { $0 + $1[keyPath: path] } }
            if lessons.count == 256 { lessons.removeFirst() }
            lessons.append(.init(tick: tick, id: law.id, sponsor: law.sponsor, policy: law.policy,
                                 condition: law.condition, success: report.success, closed: sum(\.closedHalfHours),
                                 jobs: sum(\.completions), shortages: sum(\.shortages), transfers: sum(\.repeatPayers), early: early))
        }
        defer { term = nil; estimates = [] }
        guard !early, term == law.id, council.mode.usesReflection else { return }
        var changes = [PersonalJudgement]()
        for forecast in estimates {
            guard let i = people.firstIndex(where: { $0.resident == forecast.resident }) else { continue }
            let correct = forecast.expected == report.success
            people[i].attempts += 1
            if correct { people[i].correct += 1 }
            let old = forecast.confidence
            let updated = min(95, max(10, old + (correct ? 3 : -(4 + old / 20))))
            people[i].confidence = updated
            changes.append(.init(tick: tick, resident: forecast.resident, policy: law.policy, supported: forecast.supported,
                                 expected: forecast.expected, correct: correct, before: old, after: updated))
        }
        judgements = Array((judgements + changes).suffix(48))
        if let lesson = changes.first(where: { !$0.correct }) ?? changes.first {
            publish(tick, "Self-reflection", lesson.text)
        }
    }

    /// Consult history beyond the eight detailed reviews. A younger
    /// resident can rediscover an old result, even after its author leaves.
    mutating func rediscover(_ tick: Int, in state: VillageState, outlook: inout PoliticalMemory?) {
        let day = VillageDate(ticks: tick).day
        let adults = state.lineage.people.filter { $0.stage(on: state.lineage.day).grown }
        let eligible = lessons.dropLast(8).filter { !$0.early }
        guard day.isMultiple(of: 3), !eligible.isEmpty, !adults.isEmpty else { return }
        let old = eligible[(day * 17) % eligible.count], resident = adults[day % adults.count]
        let age = day - VillageDate(ticks: old.tick).day
        let step = old.success ? 1 : -1
        outlook?.shift(resident.id, at: tick, value: old.policy.values.0, by: step,
                       reason: "after revisiting a \(age)-day-old review of “\(old.policy.title)”",
                       policy: old.policy, source: .institutional)
        if outlook?.changes.last?.tick == tick {
            publish(tick, "From the archives", "\(resident.name) revisited “\(old.policy.title)” from \(age) days ago and revised a priority.")
        }
    }
}
