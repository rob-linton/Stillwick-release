extension VillageCouncil {
    /// Give the model the first half hour. Without an accepted answer the
    /// resident rules keep public life going, including on battery previews.
    mutating func localTurn(at tick: Int, in state: VillageState) {
        guard mode.hasCouncil, !projection, (lastTurn ?? -1) < tick - NeighbourShift.midpoint,
              (7...17).contains(VillageDate(ticks: tick).hour) else { return }
        var best: (Int, CouncilIssue, Villager)?
        for person in state.lineage.people {
            guard let offer = issue(for: person.id, in: state), offer.preferred != .wait else { continue }
            let rotation = (person.id * 5 + state.neighbourhood.revision * 3) % 13
            let score = offer.priority + rotation
            if score > best?.0 ?? 0 { best = (score, offer, person) }
        }
        if let (_, offer, person) = best {
            record(offer.preferred, for: person, issue: offer, at: tick, source: "Neighbours")
        }
    }

    mutating func record(_ choice: CouncilChoice, for speaker: Villager, issue: CouncilIssue,
                         at tick: Int, source: String, argument: String? = nil, evidence: PolicyEvidence? = nil) {
        let person = PlacePerson(speaker)
        guard mode.hasCouncil, !projection, issue.actor == speaker.id, issue.slot == tick / NeighbourShift.midpoint,
              issue.id == (motion?.id ?? next), issue.revision == revision,
              issue.choices.contains(choice), issue.partner != speaker.id,
              source == "Neighbours" || LanguageReading.models.contains(source),
              (lastTurn ?? -1) < tick / NeighbourShift.midpoint * NeighbourShift.midpoint else { return }
        let model = source != "Neighbours"
        let action: String, note: String
        var changed = false, kind = CouncilEventKind.vote
        let selected = argument.flatMap { text in
            PolicyArgument.allCases.first { $0.statement(in: self, stance: choice.stance) == text }
        }
        guard argument == nil || selected != nil else { return }
        let opening = motion == nil
        let proposal = choice.policy != nil || choice == .repeal || choice == .nominate || choice == .challenge
        guard choice == .wait || opening == (proposal || choice.isInquiry) else { return }
        switch choice {
        case .wait:
            action = "held off deciding"
            note = issue.topic
        case .openInquiry, .endorseInquiry, .declineInquiry, .recommendRemedy, .clearRecord, .extendInquiry:
            guard permitsInquiry(choice, for: person, issue: issue, at: tick),
                  let event = inquiries?.respond(choice, by: person, issue: issue, at: tick, source: source) else { return }
            action = event.action(for: choice)
            note = event.note
        case .nominate, .challenge:
            let nominate = choice == .nominate
            if nominate { lastNominated = today.day } else { lastChallenge = today.day }
            motion = CouncilMotion(id: issue.id, opened: tick, kind: nominate ? .nomination : .challenge,
                                   sponsor: person, candidate: issue.peer, policy: nil, supporters: [person])
            action = nominate ? "nominated \(issue.peer.name)" : "challenged \(issue.peer.name)’s seat"
            note = nominate ? "The nominee must agree to stand." : "A recall needs a majority."
        case .accept:
            motion?.kind = .election
            action = "agreed to stand"
            note = "The nomination now goes to a vote."
        case .decline:
            motion = nil
            action = "declined the nomination"
            note = "The seat stays open."
        case .amendEmergency, .amendMeals, .amendWinter, .amendReview, .acceptTerms, .refuseTerms,
             .askEvidence, .askCost, .askDissent, .abstain:
            guard let response = deliberate(choice, by: person, issue: issue, at: tick,
                                             evidence: model ? evidence : nil) else { return }
            (kind, action, note) = response
        case .elect, .reject, .recall, .retain, .support, .oppose:
            guard var item = motion, item.amendment?.pending != true, !item.abstainers.contains(person),
                  !item.awaiting.contains(where: { $0.asker == person }) else { return }
            item.talks?.followedUp(person, choice: choice, at: tick)
            changed = item.supporters.contains(person) || item.opponents.contains(person)
            if changed { item.reconsidered.append(person.id) }
            let affirmative = choice == .elect || choice == .recall || choice == .support
            item.supporters.removeAll { $0 == person }
            item.opponents.removeAll { $0 == person }
            if affirmative { item.supporters.append(person) } else { item.opponents.append(person) }
            motion = item
            kind = .argument
            let verb = affirmative ? "backed" : "opposed"
            let reasons = issue.reason.split(separator: "\n")
            let point = affirmative ? reasons.first : reasons.last
            action = (changed ? "changed position and " : "") + verb + " “" + item.title + "”"
            let after = changed ? "After \(issue.peer.name)’s argument. " : ""
            note = after + (argument ?? String(point ?? "")) + " \(item.supporters.count) for, \(item.opponents.count) against."
        default:
            guard let rule = choice.policy ?? issue.policy else { return }
            let repeal = choice == .repeal
            lastDebate = today.day
            motion = CouncilMotion(id: issue.id, opened: tick, kind: repeal ? .repeal : .policy,
                                   sponsor: person, candidate: nil, policy: rule, supporters: [person],
                                   target: goal(rule))
            action = repeal ? "proposed ending “\(rule.title)”" : "proposed “\(rule.title)”"
            if !repeal, inquiries?.active?.phase == .listed, inquiries?.active?.policy == rule {
                inquiries?.active?.law = issue.id
                inquiries?.active?.phase = .voting
                inquiries?.active?.updated = tick
            }
            note = repeal ? rule.cost : rule.effect + " " + rule.forecast(goal(rule))
        }
        if opening { next += 1 }
        if model && choice != .wait {
            motion?.hasModel = true
            if let evidence, motion?.kind == .policy, let policy = motion?.policy,
               choice.policy != nil || kind == .argument || choice == .acceptTerms,
               let reference = CouncilProjection(tick: tick, evidence: evidence, policy: policy, condition: motion?.condition) {
                motion?.projection = reference
            }
        }
        if !today.participants.contains(person.id) { today.participants.append(person.id) }
        if changed { today.approvals += 1 }
        let votes = motion.flatMap { item -> String? in
            guard item.kind != .nomination else { return nil }
            return "\(item.supporters.count) for, \(item.opponents.count) against"
        }
        append(CouncilEvent(id: issue.id, tick: tick, actor: person, kind: kind,
                            action: action, note: note, policy: choice.policy ?? issue.policy,
                            partner: issue.partner, source: source, options: issue.choices.map(\.label),
                            choice: choice, revision: revision, changed: changed, tally: votes,
                            argument: selected, hasModel: model,
                            condition: kind == .amendment ? issue.alternative : issue.condition))
        revision += 1
        lastTurn = tick
    }

    mutating func append(_ event: CouncilEvent) {
        if events.count == 48 { events.removeFirst() }
        events.append(event)
    }
}
