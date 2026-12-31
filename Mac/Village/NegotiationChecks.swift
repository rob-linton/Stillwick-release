extension SocialLedger {
    func validNegotiations(in state: VillageState) -> Bool {
        let references = state.reflections.filter { $0.kind == .negotiation }
        var lastTick = -1
        var latest = [Int: NegotiationTurn]()
        for turn in turns {
            guard turn.tick > lastTick, turn.valid(in: state),
                  !state.remembers(turn.tick) || references.contains(where: turn.matches) else { return false }
            if let previous = latest[turn.id], turn.trigger == previous.trigger && turn.blocker == previous.blocker {
                guard turn.follows(previous) else { return false }
            } else if turns.count < Self.turnLimit || turn.trigger >= turns[0].tick {
                guard [.reschedule, .relocate, .shorten, .delegate, .wait, .withdraw, .apologise, .distance].contains(turn.stance),
                      turn.fee == 0, (turn.stance == .delegate) == (turn.helper != nil) else { return false }
            }
            if let event = events.last(where: { $0.id == turn.id && $0.tick == turn.trigger && $0.blocker == turn.blocker }) {
                guard turn.authorised(by: event) else { return false }
            } else if events.count < 64 || turn.trigger > events[0].tick { return false }
            if turn.stance == .agree || turn.stance == .withdraw && turn.helper == nil {
                guard events.contains(where: { $0.id == turn.id && $0.tick == turn.tick &&
                    (turn.stance == .agree ? $0.terms?.confirmed == turn.tick : $0.blocker == .withdrawal) }) ||
                    (events.count == 64 && turn.tick <= events[0].tick) else { return false }
            }
            latest[turn.id] = turn
            lastTick = turn.tick
        }
        guard references.allSatisfy({ row in turns.contains { $0.matches(row) } }) else { return false }
        let earliest = turns.count == Self.turnLimit ? turns[0].tick : 0
        for event in events {
            if let terms = event.terms, terms.confirmed >= earliest {
                guard let agreement = turns.first(where: { $0.tick == terms.confirmed }),
                      agreement.id == event.id, agreement.stance == .agree, agreement.actor == event.partner,
                      agreement.partner == event.actor, agreement.helper == terms.helper,
                      agreement.fee == terms.fee, agreement.street == terms.street, agreement.shortened == terms.shortened,
                      terms.confirmed != event.tick || (event.status == .deferred && event.due == agreement.due)
                else { return false }
            }
            if event.blocker == .withdrawal, event.tick >= earliest {
                guard turns.contains(where: { $0.id == event.id && $0.tick == event.tick &&
                    $0.stance == .withdraw && $0.helper == nil }) else { return false }
            }
        }
        return true
    }
}

extension NegotiationTurn {
    func matches(_ row: CognitionRecord) -> Bool {
        row.kind == .negotiation && row.agreement == id && row.tick == tick && row.actor == actor &&
            row.partner == partner && row.stance == stance && row.considered == choices
    }

    fileprivate func valid(in state: VillageState) -> Bool {
        let ids = 0..<state.lineage.nextID
        guard ids.contains(actor), ids.contains(partner), actor != partner, helper.map(ids.contains) != false,
              (0...state.elapsed).contains(tick), id >= 0 && id < trigger && trigger <= tick,
              !NightReflection.isNight(VillageDate(ticks: tick)), (2...5).contains(choices.count),
              choices.contains(stance), Set(choices).count == choices.count,
              choices.allSatisfy(CognitionKind.negotiation.stances.contains), (0...1).contains(fee),
              fee == 0 || helper != nil else { return false }
        if [.apologise, .forgive, .distance].contains(stance) {
            return helper == nil && tick - trigger < SocialLedger.day
        }
        guard let due, due > tick + SocialLedger.half, due <= state.elapsed + 8 * SocialLedger.day,
              due % NeighbourShift.duration == SocialLedger.half,
              SocialLedger.hours.contains(VillageDate(ticks: due).hour) else { return false }
        switch stance {
        case .relocate: return street != nil && helper == nil
        case .shorten: return shortened && helper == nil
        case .reschedule, .wait: return helper == nil
        case .delegate: return helper != nil && helper != actor && helper != partner && fee == 0
        case .acceptTask, .requestFee: return helper == actor && fee == (stance == .acceptTask ? 0 : 1)
        case .payFee: return helper == partner && fee == 1
        case .agree, .withdraw: return true
        default: return false
        }
    }

    fileprivate func authorised(by event: CommitmentEvent) -> Bool {
        let pair = [event.actor, event.partner]
        if shortened && event.kind == .share || stance == .shorten && event.shortened { return false }
        if [.apologise, .forgive, .distance].contains(stance) {
            return event.status == .broken && pair.contains(actor) && pair.contains(partner)
        }
        guard event.status == .deferred, event.helper == nil, let original = event.due,
              original > tick + SocialLedger.half else { return false }
        if let helper {
            guard event.kind == .share, !pair.contains(helper), original == due else { return false }
            if actor == helper { return partner == event.actor }
            if partner == helper { return actor == event.actor }
        }
        if stance == .agree { return actor == event.partner && partner == event.actor }
        if [.reschedule, .relocate, .shorten, .delegate].contains(stance) {
            return actor == event.actor && partner == event.partner
        }
        return pair.contains(actor) && pair.contains(partner)
    }

    fileprivate func follows(_ previous: Self) -> Bool {
        guard previous.helper == helper, previous.street == street, previous.due == due,
              previous.shortened == shortened else { return false }
        switch previous.stance {
        case .reschedule, .relocate, .shorten:
            return actor == previous.partner && partner == previous.actor && [.agree, .wait, .withdraw].contains(stance)
        case .delegate:
            return actor == helper && partner == previous.actor && [.acceptTask, .requestFee, .withdraw].contains(stance)
        case .requestFee:
            return actor == previous.partner && partner == helper && [.payFee, .withdraw].contains(stance) && fee == 1
        case .acceptTask, .payFee:
            return [.agree, .withdraw].contains(stance) && fee == previous.fee &&
                partner == (previous.stance == .acceptTask ? previous.partner : previous.actor) && actor != helper
        case .apologise:
            return [.forgive, .distance].contains(stance) && actor == previous.partner && partner == previous.actor
        default: return false
        }
    }
}
