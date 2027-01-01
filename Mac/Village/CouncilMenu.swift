extension VillageCouncil {
    func issue(for actor: Int, in state: VillageState) -> CouncilIssue? {
        let now = state.neighbourhood.revision * NeighbourShift.midpoint
        guard mode.hasCouncil, !projection, today.day > 0, (lastTurn ?? -1) < now,
              (7...17).contains(VillageDate(ticks: now).hour),
              let person = state.lineage.person(actor), SocialLedger.mobile(person, day: state.lineage.day),
              let mind = state.minds.mind(actor) else { return nil }
        let traits = state.social.adapted(mind)
        if let motion {
            return ballot(motion, person, traits: traits, in: state, at: now)
        }
        let representative = seats.first { $0.person.id == actor } != nil
        let own = PlacePerson(person)
        let neighbour = seats.map(\.person).first { $0 != own } ??
            state.lineage.people.first { $0.id != actor && SocialLedger.mobile($0, day: state.lineage.day) }.map(PlacePerson.init)
        guard let neighbour else { return nil }
        if mode.usesInquiries, let offer = inquiryMenu(person, traits: traits, in: state, at: now) {
            return offer
        }
        // A proposal is initiated by a representative, with other adults
        // free to support, oppose, challenge a seat or seek a repeal.
        if representative, term == nil, lastDebate != today.day {
            let scores = CouncilPolicy.allCases.map { ($0, weight($0, for: person, traits: traits, in: state)) }
            var options = scores.sorted { $0.1 > $1.1 }.prefix(3).map { $0.0 }
            var finding = ""
            if let caseFile = inquiries?.active, caseFile.phase == .listed {
                if !options.contains(caseFile.policy) { options[2] = caseFile.policy }
                finding = " Inquiry #\(caseFile.id). " + (caseFile.finding ?? "")
            }
            let menu = options.compactMap { CouncilChoice(rawValue: $0.rawValue) }
            let effects = options.map { "\($0.title). \($0.effect)" }.joined(separator: " ")
            return issue(actor, slot: state.neighbourhood.revision, peer: neighbour, topic: "Propose a temporary rule for public work.",
                         detail: effects + finding + " " + publicFacts, choices: menu, priority: 104,
                         preferred: menu[0], policy: nil)
        }
        if seats.count < 3 && lastNominated != today.day, let peer = candidate(for: person, in: state, at: now) {
            let score = state.collective.reputation(peer.id)
            return issue(actor, slot: state.neighbourhood.revision, peer: peer, topic: "Nominate \(peer.name) for an eight-day council seat?",
                         detail: "Recent public work rating \(score). They may decline. The village elects them separately.",
                         choices: [.nominate], priority: seats.isEmpty ? 103 : 94, preferred: .nominate)
        }
        if lastChallenge != today.day, let low = seats.filter({ $0.person.id != actor }).min(by: { $0.confidence < $1.confidence }),
           low.confidence < 45 || (now - low.elected >= 5 * SocialLedger.day && low.confidence < 60) {
            let trust = affinity(person, with: low.person, in: state, at: now)
            let prefer = low.confidence + trust + traits.loyalty / 6 < 99
            return issue(actor, slot: state.neighbourhood.revision, peer: low.person, topic: "Ask to recall \(low.person.name) from the council?",
                         detail: "Public confidence \(low.confidence)/100. \(publicFacts)",
                         choices: [.challenge], priority: 91, preferred: prefer ? .challenge : .wait)
        }
        if let term, term.sponsor != own, state.lineage.person(term.sponsor.id) != nil,
           lastDebate != today.day, today.day == term.reviewDay - 2 {
            let poor = recent(\.failures) > 0 || recent(\.closedHalfHours) >= 72
            let unhappy = weight(term.policy, for: person, traits: traits, in: state) < 12
            return issue(actor, slot: state.neighbourhood.revision, peer: term.sponsor, topic: "Propose ending \(term.policy.title.lowercased()) early?",
                         detail: term.policy.effect + " " + publicFacts, choices: [.repeal], priority: 84,
                         preferred: poor && unhappy ? .repeal : .wait, policy: term.policy)
        }
        return nil
    }

    func issue(_ actor: Int, slot: Int, peer: PlacePerson, topic: String, detail: String, choices: [CouncilChoice], priority: Int,
               preferred: CouncilChoice, policy: CouncilPolicy? = nil, reason: String = "") -> CouncilIssue {
        let current = motion?.kind == .repeal || choices.contains(.repeal) ? term?.condition : motion?.condition
        let offered = choices.compactMap(\.condition).first ?? (choices.contains(.acceptTerms) ? motion?.amendment?.condition : nil)
        return CouncilIssue(id: motion?.id ?? next, revision: revision, partner: peer.id, actor: actor, slot: slot,
                     choices: choices + [.wait],
                     context: topic + " " + detail, topic: topic, priority: priority, policy: policy,
                     peer: peer, preferred: preferred, reason: reason, condition: current, alternative: offered)
    }
}
