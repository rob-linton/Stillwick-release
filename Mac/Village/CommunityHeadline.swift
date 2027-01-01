extension CouncilEvent {
    /// Report the tally at the instant of this decision. A neighbour can
    /// change their mind later without rewriting the earlier account.
    var headline: String {
        if kind == .answer && !note.isEmpty {
            return summary + "  ·  " + note
        }
        let topic: String
        if choice == .wait {
            if let policy { topic = "  ·  " + policy.title }
            else if options.contains(CouncilChoice.nominate.label) { topic = "  ·  Nomination" }
            else if options.contains(CouncilChoice.accept.label) { topic = "  ·  Standing for election" }
            else if options.contains(CouncilChoice.elect.label) { topic = "  ·  Election" }
            else if options.contains(CouncilChoice.recall.label) { topic = "  ·  Recall" }
            else { topic = "  ·  Council discussion" }
        } else {
            topic = ""
        }
        return summary + topic + (tally.map { "  ·  " + $0 } ?? "")
    }
}

extension BeliefChange {
    var origin: String {
        switch source {
        case .personal: return "Personal experience"
        case .social: return "From a neighbour"
        case .institutional: return "Village history"
        }
    }

    /// Only committed scores and the recorded reason. Keep the before
    /// and after visible even when the last line of the banner is short.
    var headline: String {
        "\(resident.name)  ·  \(value.title) \(before) → \(after)\n\(reason.prefix(1).uppercased())\(reason.dropFirst())."
    }
}
