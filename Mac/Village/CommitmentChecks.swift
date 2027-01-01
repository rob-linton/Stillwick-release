extension SocialLedger {
    func validPromises(in state: VillageState) -> Bool {
        guard state.reflections.count <= CognitionRecord.limit, state.stories.history.count <= VillageStories.capacity
        else { return false }
        var previous = -1
        var due = Set<Int>()
        var open = Set<[Int]>()
        var latest = [Int: CommitmentEvent]()
        for event in events {
            guard event.tick >= previous, event.valid(in: state) else { return false }
            if let last = latest[event.id] {
                guard event.tick > last.tick || event.blocker == .withdrawal && event.tick == last.tick,
                      last.actor == event.actor, last.partner == event.partner,
                      last.kind == event.kind, event.follows(last) else { return false }
            }
            if latest[event.id] == nil, event.status != .proposed,
               events.count < 64 || event.id > events[0].tick { return false }
            previous = event.tick
            latest[event.id] = event
        }
        previous = -1
        for item in commitments {
            guard item.id > previous, item.valid(in: state) else { return false }
            if item.status.open {
                guard open.insert(item.cast.sorted()).inserted else { return false }
            }
            if let tick = item.due, !due.insert(tick).inserted { return false }
            if let latest = latest[item.id] {
                guard latest.tick == item.updated, item.actor == latest.actor, item.partner == latest.partner,
                      latest.kind == item.kind, latest.status == item.status, latest.due == item.due,
                      latest.terms == item.terms, latest.blocker == item.blocker else { return false }
            } else if events.count < 64 || item.updated > events[0].tick { return false }
            previous = item.id
        }
        // A pruned arrangement can only have left a closed event.
        return latest.values.allSatisfy { event in
            !event.status.open || commitments.contains { $0.id == event.id }
        }
    }
}

private extension CommitmentEvent {
    func valid(in state: VillageState) -> Bool {
        let ids = 0..<state.lineage.nextID
        guard ids.contains(actor), ids.contains(partner), actor != partner, [.walk, .tea, .share].contains(kind),
              (0...state.elapsed).contains(tick), (0...tick).contains(id),
              !NightReflection.isNight(VillageDate(ticks: id)) else { return false }
        if let due {
            guard (0...state.elapsed + 8 * SocialLedger.day).contains(due),
                  due % NeighbourShift.duration == NeighbourShift.midpoint,
                  SocialLedger.hours.contains(VillageDate(ticks: due).hour),
                  kind != .share || VillageDate(ticks: due).hour > 7 else { return false }
        }
        if status != .proposed && id == tick { return false }
        if let terms {
            guard id < terms.confirmed, terms.confirmed <= tick, !shortened || kind != .share,
                  [.deferred, .scheduled, .kept, .broken, .departed].contains(status),
                  (0...1).contains(terms.fee) else { return false }
            if let helper {
                guard ids.contains(helper), helper != actor && helper != partner, kind == .share else { return false }
            } else if fee != 0 { return false }
        }
        if let blocker {
            guard status == .broken || status == .deferred else { return false }
            if blocker == .withdrawal { return status == .broken && due == nil }
            if blocker == .missed { return status == .broken && due == tick }
            guard tick.isMultiple(of: NeighbourShift.duration),
                  SocialLedger.hours.contains(VillageDate(ticks: tick).hour) else { return false }
        }
        if status == .kept {
            let history = state.stories.history
            guard history.count == VillageStories.capacity && tick < history[0].tick ||
                history.contains(where: {
                    $0.tick == tick && $0.kind == activity && $0.cast == [helper ?? actor, partner] && $0.learned &&
                        $0.sponsor == (helper == nil ? nil : actor) && ($0.agreedFee ?? 0) == fee &&
                        (street == nil || street == $0.street)
                })
            else { return false }
        }
        switch status {
        case .proposed: return id == tick && due == nil
        case .accepted: return tick - id < SocialLedger.day && (due ?? 0) > tick + SocialLedger.half
        case .deferred: return (due ?? 0) > tick + SocialLedger.half
        case .declined: return tick - id < SocialLedger.day && due == nil
        case .departed: return due == nil && tick.isMultiple(of: NeighbourShift.duration) &&
            VillageDate(ticks: tick).hour == 0 && (state.lineage.person(actor) == nil ||
                state.lineage.person(partner) == nil || helper.map { state.lineage.person($0) == nil } == true)
        case .expired: return due == nil && tick - id >= SocialLedger.day && tick.isMultiple(of: NeighbourShift.duration)
        case .scheduled: return due == tick + SocialLedger.half
        case .kept: return due == tick
        case .broken: return due == tick || (due == nil && tick - id >= 3 * SocialLedger.day)
        }
    }

    func follows(_ earlier: Self) -> Bool {
        if terms?.confirmed == tick || blocker == .withdrawal {
            return earlier.status == .deferred && earlier.blocker != nil && earlier.helper == nil &&
                (earlier.due ?? 0) > tick + SocialLedger.half
        }
        guard terms == earlier.terms else { return false }
        switch earlier.status {
        case .proposed: return [.accepted, .declined, .deferred, .expired, .departed].contains(status)
        case .accepted, .deferred:
            if status == .departed { return true }
            return earlier.due == tick + SocialLedger.half && [.scheduled, .deferred, .broken].contains(status)
        case .scheduled: return (status == .kept || status == .broken) && tick == earlier.due
        default: return false
        }
    }
}

private extension SocialCommitment {
    func valid(in state: VillageState) -> Bool {
        let entry = CommitmentEvent(id: id, tick: updated, actor: actor, partner: partner,
                                    kind: kind, status: status, due: due, blocker: blocker, terms: terms)
        guard entry.valid(in: state), (0...32).contains(attempts),
              (stance == .offer && kind != .tea) || (stance == .invite && kind != .share) else { return false }
        if state.remembers(id) {
            guard let offer = state.reflections.first(where: { $0.tick == id }),
                  offer.kind == (evidence == nil ? .initiative : .exchange), offer.actor == actor,
                  offer.partner == partner, offer.stance == stance, offer.evidence?.tick == evidence else { return false }
        }
        if let evidence {
            guard evidence > 0, evidence <= id, evidence.isMultiple(of: SocialLedger.half),
                  id - evidence < 8 * SocialLedger.half else { return false }
        }
        if let agreement {
            guard agreement > id, agreement <= updated, agreement - id < SocialLedger.day,
                  ![.proposed, .expired, .declined].contains(status) else { return false }
            if state.remembers(agreement) {
                guard let reply = state.reflections.first(where: { $0.tick == agreement }),
                      reply.kind == (evidence == nil ? .response : .reply), reply.actor == partner,
                      reply.partner == actor, reply.evidence?.tick == evidence,
                      [.welcome, .postpone, .returnHelp].contains(reply.stance),
                      agreement != updated || (reply.stance == .postpone) == (status == .deferred)
                else { return false }
            }
        } else if ![.proposed, .expired, .declined, .departed].contains(status) { return false }
        if status.open {
            guard state.lineage.person(actor) != nil && state.lineage.person(partner) != nil else { return false }
            if let helper, state.lineage.person(helper) == nil { return false }
            if let due, due <= state.elapsed { return false }
        }
        switch status {
        case .accepted: return agreement == updated && attempts == 0
        case .scheduled:
            guard let call = state.stories.current, call.tick == due, matches(call),
                  state.post.call == nil, state.places.call == nil else { return false }
        case .declined:
            if state.remembers(updated) {
                return state.reflections.contains {
                    $0.tick == updated && $0.stance == .decline && $0.actor == partner && $0.partner == actor &&
                        $0.evidence?.tick == evidence
                }
            }
        case .deferred: return agreement == updated ? attempts == 0 : attempts > 0
        case .proposed, .expired: return attempts == 0
        default: break
        }
        return true
    }
}

extension VillageState {
    func remembers(_ tick: Int) -> Bool {
        reflections.count < CognitionRecord.limit || tick >= (reflections.first?.tick ?? 0)
    }
}
