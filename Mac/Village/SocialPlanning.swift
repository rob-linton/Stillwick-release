extension SocialLedger {
    /// Three horizons run on admitted time. A short aim can change after
    /// every answer. A stalled longer plan survives a change of mood.
    mutating func plan(_ row: CognitionRecord, in state: VillageState) {
        guard let mind = state.minds.mind(row.actor) else { return }
        let immediate: MindAim
        switch row.stance {
        case .invite, .welcome, .postpone, .company: immediate = .connect
        case .offer, .returnHelp, .support: immediate = .support
        case .learn: immediate = .learn
        case .supply: immediate = .provide
        case .create: immediate = .create
        default: immediate = row.aim
        }
        let partner = row.stance == .distance || row.stance == .decline ? nil : row.partner
        func put(_ horizon: PlanHorizon, _ aim: MindAim, _ target: Int?) {
            let old = plans.first { $0.actor == row.actor && $0.horizon == horizon }
            if let old, old.progress < 100 {
                let age = row.tick - old.tick
                if old.aim == aim && old.target == target { return }
                if horizon == .season && age < Self.day * 7 { return }
                if horizon == .week && age < Self.day && row.kind != .setback { return }
            }
            plans.removeAll { $0.actor == row.actor && $0.horizon == horizon }
            plans.append(SocialPlan(actor: row.actor, tick: row.tick, aim: aim, horizon: horizon,
                                    target: target, last: row.tick))
        }
        put(.today, immediate, partner)
        put(.week, row.aim, row.aim == .connect || row.aim == .support ? partner : nil)
        put(.season, mind.intention.kind, mind.intention.target)
        if plans.count > 72 { plans.removeFirst(plans.count - 72) }
    }

    /// Credit the person's own observed outcomes once. A forecast, a
    /// conversation or a skipped calendar date cannot finish the work.
    mutating func observe(_ minds: VillageMinds, homes: HouseholdEconomy, at tick: Int) {
        guard !plans.isEmpty else { return }
        let date = VillageDate(ticks: tick)
        let afterShopping = date.hour == 6 && date.minute == 30
        for mind in minds.residents {
            let recent = mind.memories.filter { $0.tick == tick }
            let provided = afterShopping && homes.account(for: mind.person)?.need == 0
            guard !recent.isEmpty || provided else { continue }
            for i in plans.indices where plans[i].actor == mind.person && plans[i].progress < 100 {
                let item = plans[i]
                guard tick - item.last >= Self.half, recent.contains(where: item.reached) ||
                    (provided && item.aim == .provide && item.target == nil) else { continue }
                let gain = item.horizon == .today ? 100 : item.horizon == .week ? 34 : 10
                plans[i].progress = min(100, item.progress + gain)
                plans[i].last = tick
            }
        }
    }
}

private extension SocialPlan {
    func reached(_ mark: MindMemory) -> Bool {
        guard target == nil || mark.other == target else { return false }
        if mark.purpose == aim { return aim != .connect || mark.other != nil }
        switch aim {
        case .provide: return mark.kind == .received
        case .connect: return mark.kind == .company || mark.kind == .received || mark.kind == .gave
        case .support: return mark.kind == .gave
        case .learn: return mark.kind == .lesson
        case .create: return mark.kind == .place && mark.purpose == .create
        }
    }
}
