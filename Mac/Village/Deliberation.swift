extension CouncilIssue {
    /// The speaker's own profile, public votes and dated experiences are
    /// admissible. Other people's hidden convictions never enter a prompt.
    func perspective(in state: VillageState) -> String {
        let council = state.council
        guard let memory = council.outlook, let profile = memory.profile(actor) else {
            return "Decide independently. Consider who bears the cost, other views and what earlier trials showed. You can disagree or wait."
        }
        let ratings = PoliticalValue.allCases.map { "\($0.title) \(profile.score($0))" }
        var lines = ["Your civic priorities out of 100. " + ratings.joined(separator: ", ") + "."]
        if let change = memory.changes.last(where: { $0.resident.id == actor }) {
            lines.append("Your last lesson (\(change.source.rawValue)). " + change.text)
        }
        if let past = memory.archive.last(where: { policy == nil || $0.policy == policy }) {
            let accuracy = past.error.map { " Forecast missed by \($0) closed site half-hours." } ?? ""
            lines.append("Review day \(VillageDate(ticks: past.tick).day). \(past.policy.title) · \(past.outcome)" + accuracy)
        }
        if let past = memory.forecasts.last(where: { (policy == nil || $0.policy == policy) && !$0.readings.isEmpty }),
           let note = past.report { lines.append(note) }
        if council.mode.usesPersuasion {
            let weight = council.influence(of: peer.id, on: actor, policy: policy, in: state)
            lines.append("Your estimate of \(peer.name)'s influence on this question is \(weight)/18. Judge their claim independently.")
        }
        if let book = council.research {
            let details = book.brief(for: actor, policy: policy)
            if !details.isEmpty { lines.append(details) }
        }
        if let term = alternative {
            lines.append("Possible amendment. \(term.effect) \(term.cost)")
        }
        lines.append("Choose a concrete response when ready. Ask for specific missing evidence if useful. Abstain for no position. Wait only if you need time.")
        return lines.joined(separator: "\n")
    }
}
