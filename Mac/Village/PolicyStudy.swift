/// Each ballot binds its proposals and optional amendment in this order.
/// A condition can change the simulation even if the policy name is unchanged.
struct PolicyStudy: Equatable, Sendable {
    let choices: [PolicyVariant]
    let review: Bool
    let debates: [Int]
    let actor: Int
    let extended: Bool
    let research: Bool
    let records: Int
    let focus: CouncilPolicy?
    let investigating: Bool
    var options: [CouncilPolicy?] { choices.map(\.rule) }

    init(_ issue: CouncilIssue, in state: VillageState) {
        actor = issue.actor
        extended = state.council.mode.usesBeliefs
        focus = issue.policy
        research = state.council.mode.usesResearch
        records = state.council.research?.records(for: issue.policy).count ?? 0
        investigating = issue.choices.contains(.recommendRemedy) || issue.choices.contains(.endorseInquiry) ||
            issue.choices.contains(.openInquiry)
        debates = state.council.history.isEmpty ? [] : issue.choices.indices.filter {
            issue.choices[$0] == .support || issue.choices[$0] == .oppose
        }
        let offered = issue.choices.compactMap(\.policy)
        let repeal = issue.choices.contains(.repeal) || state.council.motion?.kind == .repeal
        review = repeal || issue.choices.contains(.recall) || issue.choices.contains(.challenge)
        guard !offered.isEmpty || repeal || issue.policy != nil else { choices = []; return }
        var variants = [PolicyVariant(rule: state.council.policy, condition: state.council.condition)]
        for rule in offered { variants.append(PolicyVariant(rule: rule)) }
        if let rule = issue.policy {
            variants.append(PolicyVariant(rule: rule, condition: issue.condition))
            if let alternative = issue.alternative {
                variants.append(PolicyVariant(rule: rule, condition: alternative))
            }
        }
        variants.append(PolicyVariant(rule: nil))
        // Hold the active menu fixed. Additional paths are comparators,
        // not actions. The investigator cannot authorise any of them.
        if investigating && state.council.mode.usesAlternatives {
            for rule in CouncilPolicy.allCases { variants.append(PolicyVariant(rule: rule)) }
        }
        var unique = [PolicyVariant]()
        for variant in variants where !unique.contains(variant) { unique.append(variant) }
        choices = unique.count > 1 ? Array(unique.prefix(8)) : []
    }

    func accepts(_ evidence: PolicyEvidence) -> Bool {
        guard evidence.valid, evidence.rows.count == choices.count else { return false }
        return zip(choices, evidence.rows).allSatisfy { variant, row in
            variant.rule == row.policy && variant.condition == row.condition &&
                extended == (row.horizons != nil) && research == (row.horizons?.count == 4)
        }
    }

    /// Only the selected question reaches this path on the serial worker.
    /// After one temporary trial, measure the effects that persist without
    /// inventing subsequent votes or renewing the rule for another term.
    func paths(in source: VillageState, permitted: () -> Bool) -> [PolicyPath]? {
        var rows = [PolicyPath]()
        for choice in choices {
            var copy = source.scenario(choice.rule, condition: choice.condition)
            var path = PolicyPath(rule: choice.rule, condition: choice.condition)
            var shortfalls = source.council.today.shortages
            for index in 0..<(research ? 30 : extended ? 14 : 3) {
                if index == (choice.condition?.days ?? 3) { copy = copy.scenario(nil) }
                var day = PolicyPath.Day()
                let before = copy.elapsed
                for _ in 0..<48 {
                    guard permitted() else { return nil }
                    let prior = copy.council.today
                    copy.advance(NeighbourShift.midpoint, streets: source.neighbourhood.district, projecting: true)
                    let settled = copy.council.today
                    day.repeated += settled.repeatPayers - (settled.day == prior.day ? prior.repeatPayers : 0)
                    day.closed += copy.places.sites.filter { $0.built && $0.wear == 3 }.count
                    day.exposed = max(day.exposed, copy.homes.accounts.filter { $0.need > 0 }.count)
                    if copy.date.hour == 6 && copy.date.minute >= 30 { shortfalls = copy.council.today.shortages }
                }
                day.settle(copy, since: before, actor: actor, shortages: shortfalls)
                if research && [3, 7, 14, 30].contains(index + 1) {
                    day.community = CommunityOutlook(copy, shortages: shortfalls)
                    day.correction = source.council.research?.correction(choice.rule, days: index + 1)
                }
                path.days.append(day)
            }
            rows.append(path)
        }
        return rows
    }
}

struct PolicyVariant: Equatable, Sendable {
    let rule: CouncilPolicy?
    var condition: CouncilCondition? = nil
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
