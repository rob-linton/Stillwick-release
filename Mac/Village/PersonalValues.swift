/// Combine slowly acquired preferences with the resident's existing
/// nightly priorities. No extra stored copy can diverge across a restore.
struct PersonalValues: Equatable {
    let independence, ambition, security, fairness, curiosity, belonging, tradition: Int

    init(_ traits: MindTraits, _ priorities: MindValues) {
        independence = (100 - traits.sociability + traits.ambition) / 2
        ambition = traits.ambition
        security = (traits.caution + priorities.security) / 2
        fairness = (traits.generosity + priorities.community) / 2
        curiosity = traits.curiosity
        belonging = (traits.sociability + priorities.friendship) / 2
        tradition = (traits.loyalty + priorities.family) / 2
    }

    var summary: String {
        "Independence \(independence), ambition \(ambition), security \(security), fairness \(fairness), " +
        "curiosity \(curiosity), belonging \(belonging), tradition \(tradition)."
    }

    /// Small bounded preferences within an already legal menu. The
    /// timetable, spending rules, family meals and consent remain binding.
    func preference(_ action: MindChoice.Opportunity) -> Double {
        let score: Int
        switch action.aim {
        case .provide: score = security + tradition - 100
        case .connect: score = action.rivalry ? independence - fairness : belonging - independence
        case .support: score = 2 * fairness - security - 50
        case .learn: score = curiosity + ambition - 100
        case .create: score = ambition + independence - 100
        }
        let risk = (action.price > 0 || action.portion) ? security - 50 : 0
        let familiar = action.place.map { Double(tradition - 50) * $0.familiar } ?? 0
        return min(1, max(-1, (Double(score - risk) + familiar) / 120))
    }
}

extension SocialLedger {
    func values(_ mind: ResidentMind) -> PersonalValues {
        PersonalValues(adapted(mind), mind.values)
    }
}
