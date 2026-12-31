extension VillageCouncil {
    mutating func advance(_ tick: Int, in state: VillageState) {
        guard mode != .off else { return }
        if projection && term?.policy != policy && forecastStart == nil { forecastStart = tick - NeighbourShift.midpoint }
        sample(tick, state)
        guard mode == .governance, !projection else { return }
        if motion?.projection != nil { motion?.projection?.observe(tick, in: state) }
        if term?.projection != nil { term?.projection?.observe(tick, in: state) }
        let line = state.lineage
        if let outgoing = predecessor, line.person(outgoing.id) == nil { predecessor = nil }
        for seat in seats where seat.expires <= tick || line.person(seat.person.id) == nil {
            let expired = line.person(seat.person.id) != nil
            if expired { predecessor = seat.person }
            append(CouncilEvent(id: seat.id, tick: tick, actor: seat.person, kind: .departure,
                                action: expired ? "completed a term" : "left a vacant seat",
                                note: "A new nomination needs consent and an election."))
            seats.removeAll { $0.id == seat.id }
        }
        if let term, today.day >= term.reviewDay {
            let dates = Array(history.suffix(3))
            let assessment = term.policy.assess(dates, target: term.target)
            finish(term, at: tick, success: assessment.0, outcome: assessment.1)
        }
        guard var item = motion else { return }
        let reason: String?
        if line.person(item.sponsor.id) == nil || item.candidate.map({ line.person($0.id) == nil }) == true {
            reason = "A participant left before the vote."
        } else if item.kind == .challenge && !seats.contains(where: { $0.person == item.candidate }) {
            reason = "The seat is already vacant."
        } else if item.kind == .policy && !seats.contains(where: { $0.person == item.sponsor }) {
            reason = "The sponsor’s term ended."
        } else if item.kind == .repeal && term == nil {
            reason = "The rule has expired."
        } else { reason = nil }
        if let reason {
            close(item, at: tick, reason: reason)
            return
        }
        item.supporters.removeAll { line.person($0.id) == nil }
        item.opponents.removeAll { line.person($0.id) == nil }
        item.reconsidered.removeAll { line.person($0) == nil }
        motion = item
        let votes = item.supporters.count + item.opponents.count
        guard votes >= 5 || tick - item.opened >= SocialLedger.day else { return }
        guard item.kind != .nomination, item.supporters.count >= 3, item.supporters.count > item.opponents.count else {
            let reason = item.kind == .nomination ? "The nomination lapsed without consent." :
                "The vote needed a majority and at least three supporters."
            close(item, at: tick, reason: reason)
            return
        }
        resolve(item, at: tick)
        motion = nil
    }

    private mutating func close(_ item: CouncilMotion, at tick: Int, reason: String) {
        if item.kind == .challenge, let i = seats.firstIndex(where: { $0.person == item.candidate }) {
            seats[i].confidence = min(100, seats[i].confidence + 8)
        }
        append(CouncilEvent(id: item.id, tick: tick, actor: item.sponsor, kind: .vote,
                            action: "saw “\(item.title)” close", note: reason,
                            policy: item.policy, partner: item.candidate?.id, hasModel: item.hasModel))
        motion = nil
    }

    private mutating func resolve(_ item: CouncilMotion, at tick: Int) {
        let result = "\(item.supporters.count) for, \(item.opponents.count) against."
        switch item.kind {
        case .nomination: break
        case .election:
            guard let person = item.candidate, seats.count < 3 else { return }
            let confidence = 50 + 4 * (item.supporters.count - item.opponents.count)
            seats.append(CouncilSeat(person: person, elected: tick, expires: tick + 8 * SocialLedger.day,
                                     confidence: confidence, backers: item.supporters, id: item.id))
            append(CouncilEvent(id: item.id, tick: tick, actor: person, kind: .election,
                                action: "joined the council", note: "\(result) An eight-day seat.",
                                partner: item.sponsor.id, hasModel: item.hasModel))
            if let last = predecessor, last != person {
                append(CouncilEvent(id: item.id, tick: tick, actor: last, kind: .succession,
                                    action: "handed over to \(person.name)", note: "The new term begins today.",
                                    partner: person.id, hasModel: item.hasModel))
            }
            predecessor = nil
        case .challenge:
            guard let person = item.candidate else { return }
            seats.removeAll { $0.person == person }
            predecessor = person
            append(CouncilEvent(id: item.id, tick: tick, actor: person, kind: .departure,
                                action: "lost a recall vote", note: result, partner: item.sponsor.id,
                                hasModel: item.hasModel))
        case .policy:
            guard let policy = item.policy else { return }
            term = CouncilTerm(policy: policy, sponsor: item.sponsor, started: tick, reviewDay: today.day + 4,
                               supporters: item.supporters, opponents: item.opponents, target: item.target,
                               id: item.id, hasModel: item.hasModel, projection: item.projection)
            append(CouncilEvent(id: item.id, tick: tick, actor: item.sponsor, kind: .enacted,
                                action: "secured “\(policy.title)”", note: result + " " + policy.effect,
                                policy: policy, hasModel: item.hasModel))
        case .repeal:
            guard let term else { return }
            append(CouncilEvent(id: item.id, tick: tick, actor: item.sponsor, kind: .enacted,
                                action: "won the repeal of “\(term.policy.title)”", note: result,
                                policy: term.policy, hasModel: item.hasModel))
            finish(term, at: tick, success: false, outcome: "Repealed early. No full three-day comparison.")
        }
    }

    private mutating func finish(_ term: CouncilTerm, at tick: Int, success: Bool, outcome: String) {
        if reviews.count == 8 { reviews.removeFirst() }
        reviews.append(CouncilReview(term: term, tick: tick, outcome: outcome, success: success))
        let action = success ? "met the goal for" : "ended the trial of"
        append(CouncilEvent(id: term.id, tick: tick, actor: term.sponsor, kind: .review,
                            action: "\(action) “\(term.policy.title)”", note: outcome,
                            policy: term.policy, hasModel: term.hasModel))
        for i in seats.indices {
            let seat = seats[i].person
            let position = term.supporters.contains(seat) ? 1 : term.opponents.contains(seat) ? -1 : 0
            let weight = seat == term.sponsor ? 18 : 8
            seats[i].confidence = max(0, min(100, seats[i].confidence + (success ? weight : -weight) * position))
        }
        self.term = nil
    }
}
