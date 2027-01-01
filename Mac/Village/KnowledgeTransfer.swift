extension PoliticalMemory {
    mutating func remember(_ report: CouncilReview) {
        if archive.count == 32 { archive.removeFirst() }
        let forecast = report.term.projection
        let error = forecast.flatMap { p in p.samples == 144 ? abs(p.closed - p.proposed.closed) : nil }
        archive.append(PublicLesson(tick: report.tick, policy: report.term.policy,
                                    sponsor: report.term.sponsor, success: report.success,
                                    outcome: report.outcome, error: error))
    }

    mutating func consult(_ tick: Int, _ date: VillageDate, in state: VillageState) {
        let adults = state.lineage.people.filter { $0.stage(on: state.lineage.day).grown }
        guard !adults.isEmpty, !archive.isEmpty else { return }
        let id = adults[date.day % adults.count].id
        let entry = archive[(date.day * 7) % archive.count]
        let when = VillageDate(ticks: entry.tick).day
        let impact = when + 10 < date.day ? 1 : 3
        shift(id, at: tick, value: entry.policy.values.0, by: entry.success ? impact : -impact,
              reason: "after reading how “\(entry.policy.title)” \(entry.success ? "met" : "missed") its day \(when) target",
              policy: entry.policy, source: .institutional)
    }

    /// The pupil hears one lesson. No personal financial history, votes
    /// or family-wide disposition is copied into the younger generation.
    mutating func teach(_ tick: Int, _ date: VillageDate, in state: VillageState) {
        let line = state.lineage
        let eligible = line.people.filter { SocialLedger.mobile($0, day: line.day) ||
            (!$0.stage(on: line.day).grown && $0.age(on: line.day) >= 7) }
        let young = eligible.filter { !$0.stage(on: line.day).grown }
        let pupils = !young.isEmpty && date.day.isMultiple(of: 2) ? young : eligible.filter { $0.stage(on: line.day).grown }
        guard !pupils.isEmpty else { return }
        let pupil = pupils[date.day % pupils.count]
        let elders = eligible.filter { $0.stage(on: line.day).grown && pupil.birth - $0.birth >= 12 * 360 }
        guard let teacher = elders.first(where: { pupil.parents.contains($0.id) || pupil.mentor == $0.id }) ??
                elders.first(where: { $0.trade == .teacher }) ?? elders.first,
              let origin = profile(teacher.id), let learner = profile(pupil.id) else { return }
        let entry = archive.last { $0.sponsor.id == teacher.id } ?? archive.last
        let value = entry?.policy.values.0 ?? PoliticalValue.allCases[date.day % PoliticalValue.allCases.count]
        let gap = origin.score(value) - learner.score(value)
        guard gap != 0 else { return }
        let amount = gap.signum() * min(4, abs(gap) / 10 + 1)
        let topic = entry.map { " about “\($0.policy.title)”" } ?? ""
        shift(pupil.id, at: tick, value: value, by: amount, reason: "after a lesson from \(teacher.name)\(topic)",
              policy: entry?.policy, teacher: PlacePerson(teacher), source: .social)
    }
}
