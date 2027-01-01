extension VillageCouncil {
    func matches(_ record: CognitionRecord) -> Bool {
        guard let event = events.last(where: { $0.choice != nil }), record.kind == .council,
              let menu = record.considered, let decision = record.stance.councilChoice else { return false }
        if let argument = record.argument {
            guard let text = argument.statement(in: self, stance: record.stance), event.note.contains(text) else { return false }
        }
        return event.argument == record.argument && event.choice == decision && event.actor.id == record.actor && event.id == record.agreement &&
            event.tick == record.tick && event.partner == record.partner && event.revision == record.civicRevision &&
            menu.compactMap { $0.councilChoice?.label } == event.options && event.hasModel && event.source == record.model
    }

    func valid(in state: VillageState) -> Bool {
        guard !projection, forecastStart == nil, validAssembly(in: state) else { return false }
        guard inquiries?.valid(in: self, state: state) != false else { return false }
        guard mode != .off else { return self == VillageCouncil(mode: .off) }
        let line = state.lineage
        let tick = state.elapsed
        func known(_ actor: PlacePerson) -> Bool {
            (0..<line.nextID).contains(actor.id) && (0...255).contains(actor.look) &&
                line.person(actor.id).map { $0.appearance == actor.look } != false
        }
        func active(_ actor: PlacePerson) -> Bool {
            known(actor) && line.person(actor.id)?.stage(on: line.day).grown == true
        }
        func distinct(_ participants: [PlacePerson]) -> Bool {
            Set(participants.map(\.id)).count == participants.count && participants.allSatisfy(known)
        }
        func authorised(_ term: CouncilTerm) -> Bool {
            term.projection?.valid(rule: term.policy, condition: term.condition, through: tick) != false &&
                term.id > 0 && term.id < next && term.started > 0 && term.started <= tick &&
                term.reviewDay == VillageDate(ticks: term.started).day + 1 + (term.condition?.days ?? 3) &&
                validTalks(term.talks, for: term.policy, id: term.id, sponsor: term.sponsor,
                           votes: term.supporters + term.opponents, opened: nil, through: term.started, known: known) &&
                (0...1152).contains(term.target) && (3...5).contains(term.supporters.count) &&
                term.supporters.count + term.opponents.count <= 5 && term.supporters.count > term.opponents.count &&
                term.supporters.first == term.sponsor &&
                distinct(term.supporters + term.opponents)
        }
        guard history.count <= 12, history.allSatisfy({ $0.valid && $0.day > 0 && $0.day < today.day }),
              zip(history, history.dropFirst()).allSatisfy({ $0.day + 1 == $1.day }),
              today.valid, today.day == state.date.day || (today.day == 0 && history.isEmpty),
              seats.count <= 3, distinct(seats.map(\.person)), reviews.count <= 8, events.count <= 48,
              (0...state.neighbourhood.revision).contains(revision), (1...revision + 1).contains(next),
              lastTurn == events.last(where: { $0.choice != nil })?.tick,
              predecessor.map(active) != false else { return false }
        if mode == .memory { return seats.isEmpty && term == nil && motion == nil && revision == 0 && events.isEmpty }
        for seat in seats {
            guard seat.id > 0, seat.id < next, active(seat.person), seat.elected > 0, seat.elected <= tick,
                  seat.expires == seat.elected + 8 * SocialLedger.day,
                  seat.expires >= tick / NeighbourShift.midpoint * NeighbourShift.midpoint,
                  (0...100).contains(seat.confidence), (3...5).contains(seat.backers.count),
                  !seat.backers.contains(seat.person), distinct(seat.backers) else { return false }
        }
        if let term {
            guard authorised(term), term.reviewDay > today.day else { return false }
        }
        if let motion {
            let cast = motion.supporters + motion.opponents
            guard motion.projection?.valid(rule: motion.policy, condition: motion.condition, through: tick) != false,
                  motion.id == next - 1, motion.opened > 0, motion.opened <= tick,
                  motion.talks == nil || motion.kind == .policy, motion.abstainers.allSatisfy(active),
                  validTalks(motion.talks, for: motion.policy, id: motion.id, sponsor: motion.sponsor, votes: cast,
                             opened: motion.opened, through: tick, known: known),
                  motion.supporters.first == motion.sponsor, cast.count <= 5, distinct(cast), cast.allSatisfy(active),
                  motion.candidate.map(active) != false, !cast.contains(where: { $0 == motion.candidate }),
                  (0...1152).contains(motion.target),
                  Set(motion.reconsidered).count == motion.reconsidered.count,
                  Set(motion.reconsidered).isSubset(of: Set(cast.map(\.id))) else { return false }
            switch motion.kind {
            case .nomination, .election:
                guard motion.policy == nil, motion.candidate != nil, seats.count < 3,
                      !seats.contains(where: { $0.person == motion.candidate }) else { return false }
            case .challenge:
                guard motion.policy == nil, seats.contains(where: { $0.person == motion.candidate }) else { return false }
            case .policy:
                guard motion.policy != nil, term == nil, motion.candidate == nil,
                      seats.contains(where: { $0.person == motion.sponsor }) else { return false }
            case .repeal:
                guard motion.policy != nil, motion.policy == term?.policy, motion.candidate == nil else { return false }
            }
        }
        for review in reviews {
            guard authorised(review.term), review.tick > review.term.started, review.tick <= tick,
                  review.outcome.utf8.count <= 240 else { return false }
        }
        guard zip(events, events.dropFirst()).allSatisfy({ $0.tick <= $1.tick }) else { return false }
        for event in events {
            guard validMeeting(event), event.id > 0, event.id < next, event.tick > 0, event.tick <= tick, known(event.actor),
                  event.partner.map({ (0..<line.nextID).contains($0) && $0 != event.actor.id }) != false,
                  (event.tally?.utf8.count ?? 0) < 32,
                  event.argument == nil || (event.hasModel && (event.choice == .support || event.choice == .oppose)),
                  event.action.utf8.count <= 160, event.note.utf8.count <= 384 else { return false }
            if let choice = event.choice {
                guard let version = event.revision, (0..<revision).contains(version), event.partner != nil,
                      event.hasModel ? LanguageReading.models.contains(event.source) : event.source == "Neighbours",
                      event.options.contains(choice.label), event.options.contains(CouncilChoice.wait.label),
                      (2...9).contains(event.options.count), Set(event.options).count == event.options.count,
                      Set(event.options).isSubset(of: Self.labels) else { return false }
            } else if event.source != "Village" || !event.options.isEmpty || event.revision != nil { return false }
        }
        return true
    }

    static let labels = Set(CouncilChoice.allCases.map(\.label))
}

extension CouncilDay {
    var valid: Bool {
        guard day >= 0, (0...48).contains(samples), (0...samples * 8).contains(closedHalfHours),
              (0...samples).contains(libraryHours), (0...samples).contains(festivalHours),
              (0...24).contains(households), (0...households).contains(shortages),
              (0...100).contains(trust), (0...HouseholdEconomy.capital).contains(wealthGap),
              (0...1).contains(orders), (0...orders).contains(refunds), (0...2).contains(repeatPayers),
              (0...24).contains(completions), (0...completions).contains(repairs), (0...24).contains(failures),
              (0...24).contains(approvals), ordersByStreet.count == 3,
              ordersByStreet.allSatisfy({ (0...1).contains($0) }), ordersByStreet.reduce(0,+) == orders,
              participants.count <= 24, payers.count <= 2, Set(participants).count == participants.count,
              Set(payers).count == payers.count else { return false }
        return true
    }
}
