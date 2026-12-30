/// Adjust the trained preference in its original units. Near-term food
/// needs matter more than a speculative change several evenings away.
extension ForecastOutcome {
    static func value(_ menu: VillageDecision, _ choice: ForecastChoice, world: VillageState,
                      initial: VillageState, first: Double) -> Double {
        switch menu {
        case .neighbours:
            return 0.65 * first + 0.25 * social(world, since: initial)
        case .lunch:
            return 0.65 * food(world, since: initial)
        case .morning:
            guard let goal = world.post.goals.first(where: { $0.id == initial.post.next }) else { return 0 }
            switch goal.status {
            case .fulfilled: return 1.8
            case .answered: return 0.7
            case .waiting: return 0.25
            case .planned: return -0.4
            case .abandoned: return -1.5
            }
        case .place(let request):
            let site = request.sites[choice.label]
            let visitor = request.person
            guard let memory = world.places.memories.first(where: { $0.person == visitor && $0.site == site })
            else { return 0 }
            let previous = initial.places.memories.first { $0.person == visitor && $0.site == site }
            let shared = memory.companion != nil && previous?.companion != memory.companion
            return (shared ? 0.7 : 0) + 0.25 * Double(min(3, memory.count - (previous?.count ?? 0)))
        case .tea(let request):
            // Tea and the follow-up call are a joint decision. Count new
            // contact dates for the selected pairs, with diminishing returns.
            let line = initial.lineage
            func connection(_ a: Int, _ b: Int) -> Double {
                let previous = line.bond(a, b)?.dates ?? 0
                let current = world.lineage.bond(a, b)?.dates ?? previous
                return Double(min(2, max(0, current - previous))) / Double(1 + min(5, previous))
            }
            var score = 0.0
            if let host = line.holder(.tea), let guest = line.holder(Invitation.guests[choice.label].role) {
                score += connection(host.id, guest.id)
            }
            if let slot = choice.visit {
                let appointment = request.visits[slot]
                score += connection(appointment.host, appointment.guest)
            }
            return 0.5 * score + 0.15 * social(world, since: initial)
        }
    }
}
