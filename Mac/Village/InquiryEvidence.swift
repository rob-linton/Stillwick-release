extension InquiryLedger {
    /// A field observation and a dated review are separate records. Reading
    /// the same review from two archives can never add a second source.
    mutating func inspect(_ file: inout PublicInquiry, at tick: Int, in state: VillageState,
                          candidates: [Villager]) {
        guard let lead = file.investigator else { return }
        let sites = state.places.sites.filter(\.built)
        let project = state.collective.projects.last { $0.status == .failed }
        let pending = state.collective.projects.filter { $0.status.active }.count
        var associated: PlacePerson?
        var street: Visit?
        let note: String
        switch file.subject {
        case .access, .distribution:
            if let site = sites.max(by: { $0.wear < $1.wear }) {
                let condition = site.wear == 3 ? "closed" : "open"
                note = "Checked the \(site.kind.title.lowercased()). It was \(condition), with wear \(site.wear) of 3."
                associated = site.custodian
                street = site.street
            } else {
                note = "No completed site to inspect. Checked \(pending) outstanding projects."
            }
        case .funding, .fairness, .food:
            let accounts = state.homes.accounts
            let affected = accounts.filter { $0.need > 0 }.count
            let low = accounts.filter { $0.coins < $0.need + 4 }.count
            associated = candidates.first { (state.homes.account(for: $0.id)?.need ?? 0) > 0 }.map(PlacePerson.init)
            note = "Checked \(accounts.count) homes. Meal shortfalls in \(affected), thin reserves in \(low)."
        case .workforce, .reliability:
            associated = project?.leader
            street = project?.street
            note = "Checked \(pending) active projects. " + (project.map { "Latest failed proposal · \($0.kind.title)." } ?? "No retained failure.")
        }
        let peer = candidates.first { $0.id == associated?.id } ?? candidates.first
        file.sources += 1
        file.witness = peer.map(PlacePerson.init)
        publish(&file, .inspection, .inspected, by: lead, peer: file.witness ?? file.reporter,
                note: note, at: tick, street: street)
    }

    mutating func consult(_ file: inout PublicInquiry, at tick: Int, in council: VillageCouncil) {
        guard let lead = file.investigator else { return }
        var note = "No previous public review of “\(file.policy.title)” was available."
        if let report = council.reviews.last(where: { $0.term.policy == file.policy }) {
            let day = VillageDate(ticks: report.tick).day
            let outcome = day < report.term.reviewDay ? "ended early" : report.success ? "met its goal" : "missed its goal"
            note = "Day \(day). “\(file.policy.title)” \(outcome)."
            file.sources += 1
            // A summary and the detailed minutes have the same origin.
            if council.outlook?.archive.contains(where: { $0.tick == report.tick }) == true {
                file.repeated += 1
                note += " The archive quotes these same minutes."
            }
        } else if let report = council.outlook?.archive.last(where: { $0.policy == file.policy }) {
            file.sources += 1
            note = "Archived day \(VillageDate(ticks: report.tick).day). \(report.outcome)"
        }
        publish(&file, .archive, .researched, by: lead, peer: file.reporter, note: note, at: tick)
    }

    mutating func assess(_ file: inout PublicInquiry, at tick: Int, in council: VillageCouncil,
                         state: VillageState, candidates: [Villager]) {
        guard let lead = file.investigator else { return }
        // Nobody who commissioned the case or supplied testimony can
        // present it again as an independent assessment.
        let involved = events.filter { $0.id == file.id }.compactMap { event -> Int? in
            switch event.kind {
            case .opening, .assessment: return event.actor.id
            case .inspection: return event.peer?.id
            default: return nil
            }
        }
        let pool = candidates.filter { !involved.contains($0.id) }
        guard !pool.isEmpty else { return }
        let past = council.events.last { row in
            row.kind == .argument && row.policy == file.policy && row.choice == .oppose &&
                pool.contains { $0.id == row.actor.id }
        }
        let voice = pool.first { $0.id == past?.actor.id } ?? pool.max {
            skill($0.id, for: file.policy) < skill($1.id, for: file.policy)
        }!
        let person = PlacePerson(voice)
        var note: String
        if let past {
            note = "Reviewed \(person.name)’s objection from day \(VillageDate(ticks: past.tick).day). " + file.policy.cost
        } else {
            let traits = state.minds.mind(voice.id).map { state.social.adapted($0) } ?? MindTraits(voice, seed: state.seed)
            let start = council.weight(file.policy, for: voice, traits: traits, in: state)
            let point = start >= 18 ? file.policy.effect : file.policy.cost
            note = "\(person.name)’s assessment. " + point
        }
        // Endorsements are opinions. Only a new observation window adds
        // weight. The second witness can revisit an unchanged measurement.
        let prior = events.last { $0.id == file.id && $0.kind == .assessment }
        if let prior, VillageDate(ticks: prior.tick).day == VillageDate(ticks: tick).day {
            file.repeated += 1
        } else { file.sources += 1 }
        file.after = file.subject.count(in: council)
        file.witness = person
        publish(&file, .assessment, .assessed, by: person, peer: lead, note: note, at: tick)
    }
}
