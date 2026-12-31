/// The reader and owner describe only transitions the village recorded.
/// Keep generated speech separate from the facts on both timelines.
extension CommitmentStatus {
    var label: String {
        switch self {
        case .proposed: return "Proposed"
        case .accepted: return "Accepted"
        case .scheduled: return "Scheduled"
        case .deferred: return "Postponed"
        case .kept: return "Kept"
        case .broken: return "Broken"
        case .declined: return "Declined"
        case .expired: return "Expired"
        case .departed: return "Closed"
        }
    }
}

extension StoryKind {
    var promiseTitle: String {
        switch self {
        case .tea: return "Tea together"
        case .walk: return "A walk together"
        case .share: return "A shared meal"
        default: return "A visit"
        }
    }
}

extension CommitmentEvent {
    func summary(first: String, second: String) -> String {
        let invitation = kind == .share ? "offer of food" : "invitation " + (kind == .walk ? "to walk" : "to tea")
        switch status {
        case .proposed:
            switch kind {
            case .share: return "\(first) has offered \(second) a portion of food."
            case .walk: return "\(first) has asked \(second) to go for a walk."
            default: return "\(first) has invited \(second) to tea."
            }
        case .accepted:
            return "\(second) has accepted \(first)’s \(invitation)."
        case .scheduled:
            guard let due else { return "\(first) and \(second) now have a time to meet." }
            let time = VillageDate(ticks: due)
            let minute = time.minute < 10 ? "0\(time.minute)" : "\(time.minute)"
            return "\(first) and \(second) are due to meet at \(time.hour):\(minute)."
        case .deferred: return "\(first) and \(second) will have to find another time."
        case .kept:
            if kind == .share { return "\(first) kept the promise to bring \(second) food." }
            return "\(first) and \(second) met for \(kind == .walk ? "a walk" : "tea") as promised."
        case .broken: return "\(first) and \(second) could not keep their arrangement."
        case .declined: return "\(second) declined \(first)’s \(invitation)."
        case .expired: return "\(first)’s proposal to \(second) expired."
        case .departed: return "\(first) and \(second) can no longer meet. Their arrangement has closed."
        }
    }

    func shortSummary(in line: Lineage) -> String? {
        if status == .departed {
            let here = line.person(actor) ?? line.person(partner)
            return here.map { "\($0.name)’s arrangement ended after a neighbour left the register." }
        }
        guard let a = line.person(actor)?.name, let b = line.person(partner)?.name else { return nil }
        return summary(first: a, second: b)
    }
}
