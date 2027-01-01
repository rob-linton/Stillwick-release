extension VillageCouncil {
    /// Validate the recorded text on the live ballot, adopted rule and
    /// archived reviews. Historical names may outlast their residents.
    func validTalks(_ talks: CouncilTalks?, for policy: CouncilPolicy?, id: Int, sponsor: PlacePerson,
                    votes: [PlacePerson], opened: Int?, through tick: Int, known: (PlacePerson) -> Bool) -> Bool {
        let latestEvent = events.last { $0.id == id && $0.kind == .amendment }
        guard let talks else { return latestEvent == nil }
        guard let policy, mode.usesPersuasion, talks.questions.count <= 2, talks.abstainers.count <= 24,
              talks.amendment != nil || !talks.questions.isEmpty || !talks.abstainers.isEmpty,
              Set((votes + talks.abstainers).map(\.id)).count == votes.count + talks.abstainers.count,
              talks.abstainers.allSatisfy(known) else { return false }
        let pending = opened != nil
        let earliest = opened ?? max(0, tick - SocialLedger.day - NeighbourShift.midpoint)
        let latest = opened.map { $0 + SocialLedger.day } ?? (tick + SocialLedger.day)
        if let offer = talks.amendment {
            let initial = offer.supporters + offer.opponents
            guard mode.usesAmendments, offer.condition.permits(policy), known(offer.mover), offer.mover != sponsor,
                  !initial.contains(offer.mover), initial.count <= 4, initial.first == sponsor,
                  !offer.supporters.isEmpty, Set(initial.map(\.id)).count == initial.count, initial.allSatisfy(known),
                  offer.offered > earliest, offer.offered <= tick, offer.deadline == Self.deadline(offer.offered),
                  offer.deadline < latest, latestEvent.map({ $0.condition == offer.condition }) != false else { return false }
            if let decision = offer.decided {
                guard decision > offer.offered, decision <= offer.deadline, decision <= tick, offer.projection == nil,
                      decision < offer.deadline || offer.accepted == nil,
                      latestEvent.map({ $0.tick == decision && $0.actor == sponsor && $0.partner == offer.mover.id &&
                          $0.choice == offer.accepted.map { $0 ? CouncilChoice.acceptTerms : .refuseTerms } }) != false else { return false }
            } else {
                guard pending, tick < offer.deadline, offer.accepted == nil,
                      offer.projection?.valid(rule: policy, condition: offer.condition, through: tick) != false,
                      latestEvent.map({ $0.tick == offer.offered && $0.actor == offer.mover &&
                          $0.partner == sponsor.id && $0.choice == offer.condition.choice }) != false else { return false }
            }
        } else if latestEvent != nil { return false }
        var askers = Set<Int>(), previous = earliest
        for query in talks.questions {
            guard known(query.asker), query.asker != sponsor, askers.insert(query.asker.id).inserted,
                  query.tick > previous, query.tick <= tick, query.deadline == Self.deadline(query.tick),
                  query.deadline < latest else { return false }
            if let reply = query.answered {
                guard reply > query.tick, reply <= query.deadline, reply <= tick,
                      let text = query.reply, !text.isEmpty, text.utf8.count <= 384,
                      let change = query.change, (-8...8).contains(change),
                      query.witness.map({ known($0) && $0 != query.asker }) != false,
                      query.witness != nil || change == 0 else { return false }
                previous = reply
                if let followUp = query.followUp {
                    guard [.support, .oppose, .abstain].contains(followUp), let time = query.followedAt,
                          time >= reply, time <= tick else { return false }
                    previous = time
                } else if query.followedAt != nil { return false }
            } else {
                guard pending, tick < query.deadline, query.followedAt == nil, query.followUp == nil,
                      query.witness == nil, query.reply == nil, query.change == nil,
                      !votes.contains(query.asker), !talks.abstainers.contains(query.asker),
                      talks.amendment?.pending != true else { return false }
                previous = tick
            }
        }
        return true
    }

    func validMeeting(_ event: CouncilEvent) -> Bool {
        if let condition = event.condition {
            guard mode.usesAmendments, let policy = event.policy, condition.permits(policy) else { return false }
        }
        if let choice = event.choice {
            if choice.isInquiry { return mode.usesInquiries && event.kind == .vote && event.policy != nil }
            if choice.condition != nil || choice == .acceptTerms || choice == .refuseTerms {
                return event.kind == .amendment && event.condition != nil &&
                    (choice.condition == nil || choice.condition == event.condition)
            }
            if choice.question != nil { return mode.usesPersuasion && event.kind == .question && event.policy != nil }
            if choice == .abstain { return mode.usesPersuasion && event.kind == .abstention && event.policy != nil }
            return event.kind == .vote || event.kind == .argument
        }
        switch event.kind {
        case .answer: return mode.usesPersuasion && event.policy != nil && event.partner != nil
        case .amendment: return event.condition != nil && event.partner != nil
        case .question, .abstention, .argument: return false
        default: return true
        }
    }
}
