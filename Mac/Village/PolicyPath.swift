/// Only the deciding household's own reserves and anonymous population
/// statistics are passed to the local worker. No household IDs cross the pipe.
struct PolicyPath: Encodable, Equatable, Sendable {
    struct Day: Encodable, Equatable, Sendable {
        var closed = 0, exposed = 0, waiting = 0, orders = 0, finished = 0
        var worn = 0, cushion = 0, homes = 0, struggling = 0
        var ownMargin: Int?
        var community: CommunityOutlook?
        var correction: Int?
        var repairs = 0, repeated = 0

        mutating func settle(_ state: VillageState, since before: Int, actor: Int, shortages: Int) {
            for item in state.collective.projects {
                if (item.authorised ?? 0) > before { orders += 1 }
                if item.updated > before && item.status == .completed {
                    finished += 1
                    if item.repair { repairs += 1 }
                }
                if item.status.active { waiting += 1 }
            }
            worn = state.places.sites.filter { $0.built && $0.wear >= 2 }.count
            cushion = state.homes.accounts.filter { $0.coins >= $0.need + 3 }.count
            homes = state.homes.accounts.count
            struggling = shortages
            if let home = state.homes.account(for: actor) { ownMargin = home.coins - home.need }
        }
    }
    let rule: CouncilPolicy?
    let condition: CouncilCondition?
    let title: String
    init(rule: CouncilPolicy?, condition: CouncilCondition? = nil) {
        self.rule = rule
        self.condition = condition
        title = (rule?.title ?? "Ordinary queue") + (condition.map { " + " + $0.title } ?? "")
    }
    private enum CodingKeys: String, CodingKey { case days, title }
    var days = [Day]()
}
