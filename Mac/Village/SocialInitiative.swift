extension SocialLedger {
    func pendingResponse(for actor: Int, in state: VillageState) -> SocialCommitment? {
        commitments.first { item in
            guard item.status == .proposed, item.evidence == nil, item.partner == actor,
                  state.neighbourhood.revision - item.id / Self.half < Self.day / Self.half else { return false }
            // An overnight succession may have moved either person to a
            // workshop. Let the proposal expire without an invented answer.
            return item.cast.allSatisfy { id in
                guard let person = state.lineage.person(id) else { return false }
                return Self.mobile(person, day: state.lineage.day)
            }
        }
    }

    /// Prefer a familiar person or a credible introduction. A lonely
    /// newcomer can approach a neighbour without a history of invitations.
    func initiative(for actor: Int, in state: VillageState) -> Int? {
        guard let person = state.lineage.person(actor), Self.mobile(person, day: state.lineage.day),
              let mind = state.minds.mind(actor),
              hasRoom(in: state),
              obligations(actor) == 0,
              !state.reflections.contains(where: {
                  $0.kind == .initiative && $0.actor == actor && VillageDate(ticks: $0.tick).day == state.date.day
              }) else { return nil }
        let motive = plans.last { $0.actor == actor && $0.progress < 100 && $0.horizon == .today }
        let aim = motive?.aim ?? mind.intention.kind
        guard aim == .connect || aim == .support || mind.emotions.loneliness >= 35 ||
                mind.emotions.grief >= 35 || mind.intention.stalled > 1 else { return nil }
        var pick: Int?, high = Int.min
        for other in state.lineage.people where other.id != actor && person.home != other.home && Self.mobile(other, day: state.lineage.day) {
            let id = other.id
            guard obligations(id) == 0, !commitments.contains(where: {
                $0.involves(id) && $0.involves(actor) &&
                    state.neighbourhood.revision - $0.updated / Self.half < Self.day / Self.half
            }) else { continue }
            let bond = relationships.last { $0.actor == actor && $0.partner == id }
            let report = knowledge.last { $0.actor == actor && $0.subject == id }
            var score = motive?.target == id ? 50 : 0
            if let report { score += report.confidence / (report.kind == .rivalry ? -4 : 4) }
            if let belief = mind.belief(about: id) {
                score += (aim == .support ? belief.need : belief.trust) * belief.confidence / 100
            }
            if let bond {
                if adaptive {
                    let feelings = inference(actor, about: id, at: state.neighbourhood.revision * Self.half)
                    score += feelings.affinity - 50 - (feelings.caution - 50) / 2
                } else { score += (bond.affection + bond.reliability - 100) / 3 - bond.resentment / 2 }
            }
            score += (id + actor * 3 + state.date.day) % 13
            if score > high { pick = id; high = score }
        }
        return pick
    }

    static func mobile(_ person: Villager, day: Int) -> Bool {
        person.stage(on: day).grown && person.trade != .smith && person.trade != .apprentice
    }

    func context(for actor: Int, partner: Int?, in state: VillageState) -> [String] {
        var lines = [String]()
        if let target = plans.last(where: { $0.actor == actor && $0.progress < 100 }) {
            lines.append("Your \(target.horizon.rawValue) goal is to \(target.aim.title.lowercased()), \(target.progress)% complete.")
        }
        if let other = partner {
            if let tie = relationships.last(where: { $0.actor == actor && $0.partner == other }) {
                lines.append("Your view of their reliability is \(tie.reliability)/100, affection \(tie.affection), resentment \(tie.resentment).")
            }
            if let promise = commitments.last(where: { $0.involves(actor) && $0.involves(other) }) {
                lines.append("Your \(promise.activity.rawValue) arrangement with this person is \(promise.status.rawValue).")
            }
        }
        if let fact = knowledge.last(where: { $0.actor == actor && (partner == nil || $0.subject == partner) }),
           let source = state.lineage.person(fact.source), let subject = state.lineage.person(fact.subject) {
            lines.append("You heard from \(source.name) that \(subject.name) \(fact.kind.title.lowercased()). Confidence \(fact.confidence)%.")
        }
        return lines
    }

    func adjustment(_ action: MindChoice.Opportunity, in state: VillageState) -> Double {
        guard !action.rivalry else { return 0 }
        let actor = action.actor
        var score = 0.0
        for plan in plans where plan.actor == actor && plan.aim == action.aim && plan.progress < 100 {
            if let target = plan.target {
                guard target == action.other else { continue }
                score += 0.3
            }
            score += plan.horizon == .today ? 0.5 : 0.25
        }
        if let other = action.other {
            if let tie = relationships.last(where: { $0.actor == actor && $0.partner == other }) {
                if adaptive {
                    let feelings = inference(actor, about: other, at: state.elapsed)
                    score += Double(feelings.affinity + feelings.reliability - feelings.caution - 50) / 70
                } else {
                    let warmth = tie.trust + tie.affection + tie.reliability - 150
                    score += Double(warmth + tie.gratitude / 2 - tie.resentment) / 70
                }
            }
            if let fact = knowledge.last(where: { $0.actor == actor && $0.subject == other }) {
                let weight = Double(fact.confidence) / 160
                if fact.kind == .rivalry { score -= weight }
                else if fact.kind == .gave || action.aim == .support { score += weight }
            }
        }
        return min(2.5, max(-2.5, score))
    }
}
