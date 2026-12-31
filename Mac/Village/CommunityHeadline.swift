extension CouncilEvent {
    /// Report the tally at the instant of this decision. A neighbour can
    /// change their mind later without rewriting the earlier account.
    var headline: String {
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
