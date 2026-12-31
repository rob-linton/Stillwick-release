/// A choice of rules and the existing rule. The list is part of the
/// revalidated opportunity. The worker never sees the underlying save.
struct PolicyStudy: Equatable, Sendable {
    let options: [CouncilPolicy?]
    let review: Bool
    let debates: [Int]

    init(_ issue: CouncilIssue, in state: VillageState) {
        debates = state.council.history.isEmpty ? [] : issue.choices.indices.filter {
            issue.choices[$0] == .support || issue.choices[$0] == .oppose
        }
        let offered = issue.choices.compactMap(\.policy)
        let repeal = issue.choices.contains(.repeal) || state.council.motion?.kind == .repeal
        review = repeal || issue.choices.contains(.recall) || issue.choices.contains(.challenge)
        guard !offered.isEmpty || repeal || issue.policy != nil else { options = []; return }
        var rules = [state.council.policy]
        for option in offered + [issue.policy].compactMap({ $0 }) where !rules.contains(option) {
            rules.append(option)
        }
        if !rules.contains(nil) { rules.append(nil) }
        options = rules.count > 1 ? rules : []
    }

    /// Only the selected question reaches this path on the existing serial
    /// inference queue. Fork the same clock, visible streets, people and
    /// supplies for every alternative. No language calls in a projection.
    func paths(in source: VillageState, permitted: () -> Bool) -> [PolicyPath]? {
        var rows = [PolicyPath]()
        for rule in options {
            var copy = source.scenario(rule)
            var path = PolicyPath(rule: rule)
            for _ in 0..<3 {
                var day = PolicyPath.Day()
                let before = copy.elapsed
                for _ in 0..<48 {
                    guard permitted() else { return nil }
                    copy.advance(NeighbourShift.midpoint, streets: source.neighbourhood.district, projecting: true)
                    day.closed += copy.places.sites.filter { $0.built && $0.wear == 3 }.count
                    day.exposed = max(day.exposed, copy.homes.accounts.filter { $0.need > 0 }.count)
                }
                for item in copy.collective.projects {
                    if (item.authorised ?? 0) > before { day.orders += 1 }
                    if item.updated > before && item.status == .completed { day.finished += 1 }
                    if item.status.active { day.waiting += 1 }
                }
                day.worn = copy.places.sites.filter { $0.built && $0.wear >= 2 }.count
                day.cushion = copy.homes.accounts.filter { $0.coins >= $0.need + 3 }.count
                day.homes = copy.homes.accounts.count
                path.days.append(day)
            }
            rows.append(path)
        }
        return rows
    }
}

struct PolicyPath: Encodable, Equatable, Sendable {
    struct Day: Encodable, Equatable, Sendable {
        var closed = 0, exposed = 0, waiting = 0, orders = 0, finished = 0
        var worn = 0, cushion = 0, homes = 0
    }
    let rule: CouncilPolicy?
    let title: String
    init(rule: CouncilPolicy?) {
        self.rule = rule
        title = rule?.title ?? "Ordinary queue"
    }
    private enum CodingKeys: String, CodingKey { case days, title }
    var days = [Day]()
}

extension CognitionOpportunity {
    var work: CognitionTask {
        switch kind {
        case .council: return policyStudy?.review == true ? .evaluation : .community
        case .consolidation, .tomorrow: return .memory
        case .civic: return .community
        default: return .resident
        }
    }
}
