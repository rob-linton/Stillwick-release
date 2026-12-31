extension VillageCouncil {
    static func deadline(_ tick: Int) -> Int {
        tick / NeighbourShift.midpoint * NeighbourShift.midpoint + 4 * NeighbourShift.duration
    }

    mutating func deliberate(_ choice: CouncilChoice, by person: PlacePerson, issue: CouncilIssue, at tick: Int,
                             evidence: PolicyEvidence?) -> (CouncilEventKind, String, String)? {
        guard mode.usesPersuasion, var item = motion, item.kind == .policy, let policy = item.policy,
              issue.policy == policy, issue.condition == item.condition else { return nil }
        var talks = item.talks ?? CouncilTalks()
        let answer: (CouncilEventKind, String, String)
        if choice == .acceptTerms || choice == .refuseTerms {
            guard mode.usesAmendments, var offer = talks.amendment, offer.pending,
                  issue.alternative == offer.condition, tick < offer.deadline,
                  item.sponsor == person, issue.peer == offer.mover else { return nil }
            offer.decided = tick
            offer.accepted = choice == .acceptTerms
            if choice == .acceptTerms {
                // The sponsor backs the new text. The mover and everyone
                // else must explicitly choose again, even if they said yes.
                let old = "\(item.supporters.count) for, \(item.opponents.count) against."
                item.supporters = [person]
                item.opponents = []
                item.reconsidered = []
                talks.abstainers = []
                item.projection = offer.projection
                item.target = goal(policy, days: offer.condition.days)
                answer = (.amendment, "accepted “\(offer.condition.title)” and reopened voting",
                          "Discarded the old tally of \(old) \(offer.condition.effect) \(policy.forecast(item.target, days: offer.condition.days))")
            } else {
                answer = (.amendment, "refused “\(offer.condition.title)” and kept the original vote", offer.condition.cost)
            }
            offer.projection = nil
            talks.amendment = offer
        } else {
            guard item.sponsor == issue.peer, item.sponsor != person, item.amendment?.pending != true,
                  !item.abstainers.contains(person), !item.supporters.contains(person), !item.opponents.contains(person),
                  !item.awaiting.contains(where: { $0.asker == person }) else { return nil }
            if choice == .abstain {
                talks.abstainers.append(person)
                talks.followedUp(person, choice: choice, at: tick)
                answer = (.abstention, "abstained on “\(item.title)”", "No vote counted. This decision stands for the current wording.")
            } else {
                guard item.awaiting.isEmpty, Self.deadline(tick) < item.opened + SocialLedger.day else { return nil }
                if let condition = choice.condition {
                    guard mode.usesAmendments, talks.amendment == nil, condition.permits(policy),
                          issue.alternative == condition else { return nil }
                    let path = evidence.flatMap { CouncilProjection(tick: tick, evidence: $0, policy: policy, condition: condition) }
                    talks.amendment = CouncilAmendment(mover: person, condition: condition, offered: tick,
                                                      deadline: Self.deadline(tick), supporters: item.supporters,
                                                      opponents: item.opponents, projection: path)
                    answer = (.amendment, "asked \(item.sponsor.name) to add “\(condition.title)”",
                              "\(condition.effect) \(condition.cost) Voting pauses for the sponsor’s decision.")
                } else if let kind = choice.question {
                    guard talks.questions.count < 2, !talks.questions.contains(where: { $0.asker == person }) else { return nil }
                    talks.questions.append(CouncilQuestion(asker: person, kind: kind, tick: tick, deadline: Self.deadline(tick)))
                    answer = (.question, "deferred a vote to \(kind.title.lowercased())",
                              "The request closes in four village hours. Only a later ballot counts.")
                } else { return nil }
            }
        }
        item.talks = talks
        motion = item
        return answer
    }
}

extension CouncilTalks {
    mutating func followedUp(_ resident: PlacePerson, choice: CouncilChoice, at tick: Int) {
        guard let index = questions.firstIndex(where: {
            $0.asker == resident && $0.answered != nil && $0.followUp == nil
        }) else { return }
        questions[index].followedAt = tick
        questions[index].followUp = choice
    }
}
