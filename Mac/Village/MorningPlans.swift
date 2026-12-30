extension PostOffice {
    /// Close a plan if a participant leaves. A new person taking their
    /// counter cannot open their post. No back pay or missed mail on a skip.
    mutating func morning(_ time: Int, line: Lineage, homes: HouseholdEconomy) {
        let today = VillageDate(ticks: time).day
        for i in goals.indices where goals[i].status.active {
            let g = goals[i]
            let gone = line.person(g.owner) == nil || line.person(g.partner) == nil
            if gone || today - VillageDate(ticks: g.start).day >= 9 {
                goals[i].status = .abandoned
                for j in letters.indices where letters[j].goal == g.id && letters[j].phase != .read {
                    letters[j].phase = .returned
                }
                note(.abandoned, g.id, g.owner, line.day, time)
            } else if g.status != .planned || !canPay(g, homes) {
                goals[i].attempts += 1
                note(.deferred, g.id, g.owner, line.day, time)
            }
        }
    }

    func canPay(_ goal: Ambition, _ homes: HouseholdEconomy) -> Bool {
        guard let account = homes.account(for: goal.owner) else { return false }
        return goal.cost == 0 || account.coins >= goal.cost + account.need
    }

    mutating func dawn(_ tick: Int, line: Lineage, homes: HouseholdEconomy, stories: VillageStories) {
        defer { pending = nil }
        let menu = GoalMenu(day: VillageDate(ticks: tick).day, line: line, homes: homes, post: self, stories: stories)
        guard !menu.offers.isEmpty else { return }
        let label = pending.flatMap { choice -> Int? in
            guard choice.revision + 1 == tick / NeighbourShift.midpoint,
                  menu.offers.indices.contains(choice.label) else { return nil }
            return choice.label
        }
        let plan = menu.offers[label ?? 0]
        // Keep complete correspondence for each retained goal, even if a
        // younger goal finishes first. Bound the two ledgers together.
        if goals.count == 10, let i = goals.firstIndex(where: { !$0.status.active }) {
            let id = goals.remove(at: i).id
            letters.removeAll { $0.goal == id }
            log.removeAll { $0.goal == id }
        }
        let goal = Ambition(id: next, owner: plan.owner, partner: plan.partner, day: line.day,
                            start: tick, kind: plan.kind, learned: label != nil)
        goals.append(goal)
        note(.chose, goal.id, plan.owner, line.day, tick)
        next += 1
    }

    /// A previous letter can prompt a reply or a visit. A family may need
    /// another pay day before it can accept a parcel from the workshop.
    func wantsReply(_ goal: Ambition, answer: Villager) -> Bool {
        switch goal.kind {
        case .tackle, .bench, .garden: return true
        case .care, .teach, .learn: return false
        case .concert, .reunion: return answer.sociability <= 7
        }
    }
}
