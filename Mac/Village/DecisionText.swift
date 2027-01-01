/// Both hosts use these same short, factual lines. An offer can be
/// reported before it succeeds. Never quote an unverified model draft.
extension NegotiationTurn {
    func decisionText(_ name: (Int) -> String) -> String {
        let a = name(actor), b = name(partner)
        switch stance {
        case .reschedule:
            if let due {
                let date = VillageDate(ticks: due)
                let minute = date.minute < 10 ? "0\(date.minute)" : "\(date.minute)"
                return "\(a) suggested meeting \(b) on day \(date.day) at \(date.hour):\(minute)."
            }
        case .relocate:
            if let street {
                let place = street == .market ? "at the market" : "on the \(street.rawValue) street"
                return "\(a) suggested meeting \(b) \(place)."
            }
        case .delegate: return "\(a) asked \(helper.map(name) ?? b) to bring a portion of food."
        case .apologise: return "\(a) apologised to \(b) for the missed arrangement."
        case .forgive: return "\(a) accepted \(b)’s apology."
        default: break
        }
        return "\(a) \(detail)."
    }

    func decisionText(in line: Lineage) -> String? {
        guard line.person(actor) != nil, line.person(partner) != nil,
              helper.map({ line.person($0) != nil }) != false else { return nil }
        return decisionText { line.person($0)!.name }
    }
}

extension LearningEvent {
    func lesson(for name: String) -> String {
        "\(name) \(reason.title.lowercased()). \(quality.title) changed from \(before) to \(after)."
    }
}
