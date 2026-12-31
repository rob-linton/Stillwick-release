extension VillageStories {
    func valid(in state: VillageState) -> Bool {
        guard history.count <= Self.capacity,
              history.count == Self.capacity || (history.first?.id ?? 1) == 1 else { return false }
        var prior = 0, last = -1, familyDate = -1, marketDate = -1
        var causes = Set<Int>()
        for event in history {
            guard event.valid(in: state), event.tick > last, event.tick <= state.elapsed,
                  prior == 0 || event.id == prior + 1 else { return false }
            let day = VillageDate(ticks: event.tick).day
            guard day == marketDate ? event.day == familyDate : event.day > familyDate,
                  day != state.date.day || event.day == state.lineage.day else { return false }
            marketDate = day
            familyDate = event.day
            if let cause = event.cause {
                guard causes.insert(cause).inserted, linked(event, to: cause) else { return false }
            }
            prior = event.id
            last = event.tick
        }
        // Check the overlap of the two independently bounded journals.
        // A gift is always the last household entry for its settlement.
        for item in state.homes.transfers where item.kind == .gift {
            if let first = history.first, item.tick >= first.tick || history.count < Self.capacity {
                guard history.contains(where: { $0.kind.transfers && $0.tick == item.tick &&
                    $0.day == item.day && $0.cast[0] == item.from && $0.cast[1] == item.to &&
                    $0.sponsor == item.sponsor && ($0.agreedFee ?? 0) == item.coins }) else { return false }
            } else if history.isEmpty { return false }
        }
        let cutoff = state.homes.transfers.count == HouseholdEconomy.history ? state.homes.transfers.first?.tick ?? 0 : 0
        for event in history where event.kind.transfers && event.tick >= cutoff {
            guard state.homes.transfers.contains(where: { $0.kind == .gift && $0.tick == event.tick })
            else { return false }
        }
        if let pending {
            guard state.date.minute >= 30, StoryPlan.hours.contains(state.date.hour + 1),
                  StoryRequest.forecast(state).accepts(pending, revision: state.neighbourhood.revision)
            else { return false }
        }
        let call = state.life.appointment
        let mid = NeighbourShift.midpoint
        let settlement = state.elapsed / (mid * 2) * (mid * 2) + mid
        guard let event = current else {
            // Public inspections have a separate pinned cast and site.
            // Legacy evening appointments can also lack a story.
            guard last != settlement else { return false }
            if let group = state.council.assembly {
                return call?.occasion == .visit && group.cast == call?.cast && group.street == call?.street
            }
            if let group = state.collective.call {
                return call?.occasion == .visit && group.cast == call?.cast && group.street == call?.street
            }
            if call?.occasion == .visit || call?.occasion == .help {
                return state.date.hour == 20 && call?.cast.count == 2
            }
            return true
        }
        guard event.valid(in: state), event.day == state.lineage.day,
              event.tick == settlement,
              event.cast == call?.cast, event.street == call?.street, event.kind.occasion == call?.occasion,
              event.cast.allSatisfy({ state.lineage.person($0) != nil }) else { return false }
        if SocialLedger.hours.contains(state.date.hour) {
            guard let item = state.social.appointment(at: event.tick), item.matches(event) else { return false }
        }
        if event.tick <= state.elapsed {
            guard history.last == event else { return false }
            return !event.kind.transfers || state.homes.transfers.contains {
                $0.kind == .gift && $0.tick == event.tick && $0.from == event.cast[0] && $0.to == event.cast[1]
            }
        }
        if let cause = event.cause, causes.contains(cause) || !linked(event, to: cause) { return false }
        guard prior + 1 == event.id else { return false }
        if let item = state.social.appointment(at: event.tick) {
            return item.status == .scheduled && item.matches(event) &&
                event.learned && event.cause == nil && item.canMeet(state.life, town: state.neighbourhood,
                                                                 homes: state.homes, hour: state.date.hour)
        }
        let plan = StoryPlan(life: state.life, town: state.neighbourhood, homes: state.homes,
                             recent: history, tick: state.elapsed)
        let proposal = StoryProposal(kind: event.kind, cast: event.cast, cause: event.cause)
        return event.learned ? plan.options.count > 1 && plan.options.contains(proposal) : plan.fallback == proposal
    }

    private func linked(_ event: StoryEvent, to cause: Int) -> Bool {
        guard let gift = history.first(where: { $0.id == cause }) else {
            return cause < (history.first?.id ?? 1)
        }
        return gift.kind.transfers && gift.cast.count >= 2 && gift.cast[1] == event.cast[0] &&
            (gift.cast[0] == event.cast[1]) == (event.kind == .repay) &&
            VillageDate(ticks: gift.tick).day < VillageDate(ticks: event.tick).day
    }
}

private extension StoryEvent {
    func valid(in state: VillageState) -> Bool {
        guard (1...1_200_000_000).contains(id), (0...state.lineage.day).contains(day),
              (0...1_000_000_000_000).contains(tick),
              tick % NeighbourShift.duration == NeighbourShift.midpoint,
              StoryPlan.hours.contains(VillageDate(ticks: tick).hour) ||
                (SocialLedger.hours.contains(VillageDate(ticks: tick).hour) &&
                    [.tea, .walk, .wave, .share].contains(kind) && learned && cause == nil),
              (2...4).contains(cast.count), cast.count == 2 || kind.gathering,
              Set(cast).count == cast.count, cast.allSatisfy({ (0..<state.lineage.nextID).contains($0) })
        else { return false }
        if let sponsor {
            guard kind == .share, SocialLedger.hours.contains(VillageDate(ticks: tick).hour),
                  (0..<state.lineage.nextID).contains(sponsor), !cast.contains(sponsor),
                  let agreedFee, (0...1).contains(agreedFee) else { return false }
        } else if agreedFee != nil { return false }
        if kind.gathering {
            guard !learned, kind == VillageEvents.celebration(on: day, hour: VillageDate(ticks: tick).hour)
            else { return false }
        }
        if kind == .traveller {
            guard !learned, day != state.lineage.day || state.lineage.events.contains(where: {
                $0.kind == .arrival && $0.subject == cast[1]
            }) else { return false }
        }
        if let cause { return (1..<id).contains(cause) && (kind == .share || kind == .repay) }
        return kind != .repay
    }
}
