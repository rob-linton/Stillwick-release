/// Translate the simulation's closed menu in both directions. Public project
/// numbers and personal agreement numbers are scoped by the kind of receipt.
extension CollectiveChoice {
    var stance: CognitionStance {
        switch self {
        case .postpone: return .civicPostpone
        case .agree: return .civicAgree
        case .decline: return .civicDecline
        case .propose: return .civicPropose
        case .back: return .civicBack
        case .object: return .civicObject
        case .fund: return .civicFund
        case .supply: return .civicSupply
        case .work: return .civicWork
        case .withdraw: return .civicWithdraw
        case .wait: return .civicWait
        }
    }
}

extension CognitionStance {
    var collectiveChoice: CollectiveChoice? { CollectiveChoice.allCases.first { $0.stance == self } }
}

extension CognitionIssue {
    static func publicWork(for actor: Int, in state: VillageState) -> Self? {
        guard state.social.adaptive, state.collective.enabled,
              let issue = state.collective.issue(for: actor, in: state),
              (2...9).contains(issue.choices.count),
              Set(issue.choices).count == issue.choices.count else { return nil }
        return Self(kind: .civic, priority: issue.priority,
                    partner: issue.partner == actor ? nil : issue.partner, civic: issue)
    }
}

extension CollectiveIssue {
    /// Separate facts this speaker can know from private household accounts.
    /// The actor's own budget and experience come from ResidentContext.
    func brief(in state: VillageState) -> String {
        let other = state.collective.projects.filter { $0.status.active && $0.id != id }
            .prefix(2).map { "\($0.kind.title), \($0.shortage.lowercased())" }
        var lines = [context, "The organiser's public record is \(state.collective.reputation(project.leader.id)) on a scale of -10 to 10."]
        if !other.isEmpty { lines.append("Competing work. " + other.joined(separator: ". ") + ".") }
        if choices.contains(.withdraw) && partner == project.leader.id {
            lines.append("If the organiser withdraws, the whole proposal closes without charge.")
        }
        if choices.contains(.postpone) {
            lines.append("Asking for another day suspends payment. The organiser can agree or release your pledge.")
        }
        lines.append("Decide for yourself. Consider the bottleneck, competing projects and costs at home. A pledge is conditional. Nobody else is bound by your answer.")
        return lines.joined(separator: "\n")
    }
}
