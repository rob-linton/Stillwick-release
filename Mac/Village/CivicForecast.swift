/// One row per choice for the local Metal worker. Each response sees the
/// same shocks. Reveal public pledges, the speaker's assessment of others
/// and their own cushion only. The forecast cannot spend or bind anything.
struct CivicForecast: Encodable, Equatable, Sendable {
    struct Option: Encodable, Equatable, Sendable {
        let supporters, objections, funds, supplies, workers: Int
        let personalCost, personalShift, later, open: Int
    }

    let coordination, cushion, competition: Int
    let actions: [Option]

    init(_ issue: CollectiveIssue, actor: Int, in state: VillageState) {
        let plan = issue.project
        let slot = state.neighbourhood.revision * NeighbourShift.midpoint
        let confidence = state.social.inference(actor, about: issue.partner, at: slot)
        let standing = state.collective.reputation(plan.leader.id)
        coordination = min(100, max(0, (actor == issue.partner ? 50 : confidence.reliability) + 3 * standing))
        // Hold the household's last two coins back, as for a project order.
        let household = state.homes.account(for: actor)
        cushion = min(8, max(0, (household?.coins ?? 0) - (household?.need ?? 0) - 2))
        competition = min(3, state.collective.projects.filter { $0.id != issue.id && $0.status.active }.count)
        actions = issue.choices.map { choice in
            func holds(_ list: [PlacePerson], _ offered: CollectiveChoice) -> Bool {
                choice == offered || (choice != .withdraw && list.contains { $0.id == actor })
            }
            func count(_ list: [PlacePerson], _ offered: CollectiveChoice) -> Int {
                let release = choice == .decline || (choice == .wait && issue.choices.contains(.agree))
                let others = list.filter { $0.id != actor && (!release || $0.id != plan.request?.id) }.count
                return min(3, others + (holds(list, offered) ? 1 : 0))
            }
            let withdraw = choice == .withdraw || choice == .object
            let wasHere = plan.supporters.contains { $0.id == actor }
            let joins = !withdraw && (choice != .wait || wasHere)
            let support = plan.supporters.filter { $0.id != actor }.count + (joins ? 1 : 0)
            let objects = plan.opponents.filter { $0.id != actor }.count +
                (choice == .object || (choice == .wait && plan.opponents.contains { $0.id == actor }) ? 1 : 0)
            let pay = holds(plan.funders, .fund) || holds(plan.suppliers, .supply)
            let later = choice == .agree || choice == .postpone
            let timely = !later || plan.laterDay(at: slot) <= VillageDate(ticks: plan.opened).day + 6
            let started = choice == .propose || !issue.choices.contains(.propose)
            let cancelled = choice == .withdraw && actor == plan.leader.id
            return Option(supporters: min(64, support), objections: min(64, objects),
                          funds: plan.repair ? -1 : count(plan.funders, .fund),
                          supplies: count(plan.suppliers, .supply), workers: count(plan.workers, .work),
                          personalCost: pay ? 1 : 0, personalShift: holds(plan.workers, .work) ? 1 : 0,
                          later: later ? 1 : 0, open: started && timely && !cancelled ? 1 : 0)
        }
    }
}
