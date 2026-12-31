enum LearningReason: String, Codable {
    case give, receive, disappointment, support, mentor, loss, shortage, plenty, repair, cooperation

    var title: String {
        switch self {
        case .give: return "Gave help"
        case .receive: return "Received help"
        case .disappointment: return "Faced a setback"
        case .support: return "Supported a neighbour"
        case .mentor: return "Shared a lesson"
        case .loss: return "Lost someone close"
        case .shortage: return "Fell short of provisions"
        case .plenty: return "Had provisions to spare"
        case .repair: return "Made peace"
        case .cooperation: return "Kept an arrangement"
        }
    }

    var quality: LearnedQuality {
        switch self {
        case .give, .receive: return .generosity
        case .disappointment, .shortage, .plenty: return .caution
        case .support: return .ambition
        case .mentor: return .curiosity
        case .loss: return .sociability
        case .repair, .cooperation: return .loyalty
        }
    }

    /// A household's circumstances carry more weight during childhood.
    /// Grief can prompt a search for company or a retreat into solitude.
    func weight(for mind: ResidentMind, growing: Bool) -> Int {
        switch self {
        case .give: return 1
        case .receive, .support, .disappointment: return 3
        case .shortage: return growing ? 4 : 2
        case .plenty: return growing ? -2 : -1
        case .mentor: return growing ? 6 : 2
        case .loss: return mind.traits.sociability >= 50 ? 6 : -6
        case .repair: return 6
        case .cooperation: return 2
        }
    }

    var needsPartner: Bool { self != .plenty && self != .shortage }
}

struct LearningEvent: Codable, Equatable {
    let actor, tick: Int
    let partner: Int?
    let reason: LearningReason
    let quality: LearnedQuality
    let before, after: Int

    private enum CodingKeys: String, CodingKey {
        case actor = "a", tick = "t", partner = "p", reason = "r"
        case quality = "q", before = "b", after = "e"
    }
}
