extension FeedChange {
    static func ambition(_ goal: Ambition, _ line: Lineage) -> Self? {
        guard goal.learned, let a = line.person(goal.owner)?.name,
              let b = line.person(goal.partner)?.name else { return nil }
        let plan: String
        switch goal.kind {
        case .tackle: plan = "get fishing tackle from \(b)"
        case .garden: plan = "obtain garden seeds from \(b)"
        case .bench: plan = "build a bench with \(b)’s help"
        case .concert: plan = "arrange festival music with \(b)"
        case .teach: plan = "give \(b) a lesson"
        case .learn: plan = "learn a skill from \(b)"
        case .reunion: plan = "reconnect with \(b)"
        case .care: plan = "check on \(b)"
        }
        return Self(goal.start, .choice, "\(a)’s new goal is to \(plan).")
    }

    static func progress(_ state: VillageState, at tick: Int) -> Self? {
        for record in state.post.log.reversed() {
            guard record.tick == tick else { break }
            if let row = progress(state, record) { return row }
        }
        return nil
    }

    /// The model chose the goal. Rules handle every later step. Report
    /// changes in the plan's status and finances, never describe a gesture.
    static func progress(_ state: VillageState, _ record: PostRecord) -> Self? {
        guard let goal = state.post.goals.first(where: { $0.id == record.goal }), goal.learned,
              let a = state.lineage.person(goal.owner)?.name,
              let b = state.lineage.person(goal.partner)?.name else { return nil }
        let plan: String
        switch goal.kind {
        case .learn, .teach: plan = "lesson"
        case .reunion: plan = "reunion"
        case .care: plan = "care visit"
        case .garden: plan = "garden project"
        case .tackle: plan = "tackle order"
        case .concert: plan = "concert plan"
        case .bench: plan = "bench project"
        }
        let text: String
        switch record.step {
        case .wrote:
            text = "\(a)’s \(plan) now depends on a message reaching \(b)."
        case .replied: text = "\(a)’s \(plan) is waiting for \(b)’s reply to arrive."
        case .read: text = "\(a)’s \(plan) with \(b) moved from waiting to answered."
        case .deferred: text = "\(a)’s \(plan) with \(b) is still pending after the daily review."
        case .abandoned: text = "\(a)’s \(plan) with \(b) is no longer an active goal."
        case .finished:
            if goal.cost > 0 {
                let cost = goal.cost == 1 ? "1 credit" : "\(goal.cost) credits"
                text = "\(a)’s household spent \(cost) to complete the \(plan) with \(b)."
            } else {
                text = "\(a)’s \(plan) with \(b) is now complete."
            }
        default: return nil
        }
        return Self(record.tick, .effect, text)
    }
}
