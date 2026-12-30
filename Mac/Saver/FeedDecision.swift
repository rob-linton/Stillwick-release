extension FeedChange {
    /// The five ranking requests supply six decisions. The optional evening
    /// slot is independent of the tea guest, though they share a reply.
    static func decision(_ state: VillageState, at tick: Int) -> Self? {
        let date = VillageDate(ticks: tick), line = state.lineage
        let town = state.neighbourhood, society = town.society
        guard date.minute == 0 else { return nil }
        func name(_ role: Neighbour) -> String? { line.holder(role.role)?.name }
        func booked(_ call: MarketCall) -> Bool {
            town.bookings.contains { $0.call == call && !$0.waiting }
        }
        if let event = state.stories.current, event.tick == tick + NeighbourShift.midpoint {
            return encounter(event, line)
        }
        switch date.hour {
        case 6:
            guard let visit = state.places.lastVisit, visit.learned, visit.day == date.day,
                  let call = state.places.call, call.action == .visit, call.site == visit.site,
                  call.start == tick else { return nil }
            return Self(tick, .choice, "\(visit.visitor.name)’s dawn destination is now the \(call.kind.title.lowercased()).")
        case 7:
            guard let goal = state.post.goals.last, goal.start == tick else { return nil }
            return ambition(goal, line)
        case 12:
            guard let help = society.help, help.day == date.day, help.modelled,
                  booked(help.call), let baker = name(.baker) else { return nil }
            if let role = help.recipient {
                guard let recipient = name(role) else { return nil }
                return Self(tick, .choice, "\(baker) reserved one loaf for \(recipient)’s household.")
            }
            return Self(tick, .choice, "\(baker) kept the bread in stock. No noon gift was allocated.")
        case 19:
            guard let tea = society.invitation, tea.day == date.day, tea.provider == TeaRanker.version,
                  booked(.visit(tea.guest, .tea)), let host = name(.tea), let guest = name(tea.guest)
            else { return nil }
            return Self(tick, .choice, "\(guest) was selected from \(Invitation.guests.count) candidates for tea with \(host).")
        case 20:
            guard let visit = evening(state), let a = line.person(visit.host), let b = line.person(visit.guest)
            else { return nil }
            let plan = visit.activity == .lesson ? "a lesson" : visit.activity == .help ? "a care visit" : "a visit"
            return Self(tick, .choice, "\(a.name) and \(b.name) are now scheduled for \(plan).")
        default: return nil
        }
    }

    static func evening(_ state: VillageState) -> EveningVisit? {
        let date = state.date
        guard date.hour == 20, let tea = state.neighbourhood.society.invitation,
              tea.day == date.day, tea.provider == TeaRanker.version, let slot = tea.visitSlot,
              let call = state.life.appointment else { return nil }
        let visits = state.lineage.eveningVisits(on: date.day, legacySlot: tea.visitList == nil)
        guard visits.indices.contains(slot) else { return nil }
        let visit = visits[slot]
        let pair = visit.activity == .lesson ? [visit.guest, visit.host] : [visit.host, visit.guest]
        guard call.cast == pair, call.occasion == visit.activity else { return nil }
        return visit
    }

    static func encounter(_ event: StoryEvent, _ line: Lineage) -> Self? {
        guard event.learned, event.cast.count >= 2, let a = line.person(event.cast[0])?.name,
              let b = line.person(event.cast[1])?.name else { return nil }
        let text: String
        switch event.kind {
        case .share, .feast: text = "\(b) was chosen to receive a meal from \(a)."
        case .repay: text = "\(a) will return a past favour with a meal for \(b)."
        case .comfort: text = "\(a) was chosen to support \(b) after a loss."
        case .escort: text = "\(a) was paired with \(b) for a supervised outing."
        case .rivalry: text = "\(a) and \(b) were assigned a tense encounter, with no friendship gain."
        case .traveller: text = "\(a) was chosen to welcome \(b) to the village."
        case .flowers: text = "\(a) chose a gift of flowers for \(b)."
        case .walk: text = "\(a) and \(b) were paired for a walk."
        case .tea: text = "\(b) was chosen for a tea visit with \(a)."
        case .wave: text = "\(a) and \(b) were paired for a brief greeting."
        case .picnic, .lanterns, .fireside:
            text = "\(a) and \(b) joined a group of \(event.cast.count) selected for a gathering."
        }
        return Self(event.tick - NeighbourShift.midpoint, .choice, text)
    }
}
