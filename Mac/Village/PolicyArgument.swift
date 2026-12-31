/// A second, independent selection of public evidence. The model can
/// choose an emphasis but cannot insert a number, quote or private memory.
enum PolicyArgument: String, Codable, CaseIterable, Sendable {
    case access, contributions, food, delivery

    func statement(in council: VillageCouncil, stance: CognitionStance) -> String? {
        guard let motion = council.motion, let rule = motion.policy,
              stance == .councilSupport || stance == .councilOppose else { return nil }
        let side = (stance == .councilSupport) != (motion.kind == .repeal)
        let days = council.history.suffix(3)
        let point = side ? rule.effect : rule.cost
        guard !days.isEmpty else { return nil }
        let fact: String
        switch self {
        case .access: fact = "Closed site half-hours · \(council.recent(\.closedHalfHours))"
        case .contributions: fact = "Repeat contributions · \(council.recent(\.repeatPayers))"
        case .food: fact = "Household shortfalls after shopping · \(council.recent(\.shortages))"
        case .delivery: fact = "Proposals closed without an order · \(council.recent(\.failures))"
        }
        return "\(point) \(fact) over \(days.count) recorded \(days.count == 1 ? "date" : "dates")."
    }
}

extension CouncilIssue {
    func briefing(in council: VillageCouncil) -> String {
        var brief = context
        if let reply = council.events.last(where: {
            $0.id == id && $0.actor == peer && $0.kind == .argument
        }) {
            brief += "\n\(peer.name)'s public argument. \(reply.note)"
        }
        if choices.contains(.support) || choices.contains(.oppose), !council.history.isEmpty {
            brief += "\nWhich public concern matters most? Recent records. " +
                "Closed site half-hours \(council.recent(\.closedHalfHours)), " +
                "repeat contributions \(council.recent(\.repeatPayers)), " +
                "meal shortfalls \(council.recent(\.shortages)), " +
                "proposals closed without an order \(council.recent(\.failures))."
        }
        return brief
    }
}
