/// Only a completed encounter goes in the chronicle. A cause always
/// refers to a specific exchange between these two permanent identities.
enum StoryKind: String, CaseIterable, Codable {
    case walk, wave, tea, comfort, escort, flowers, share, repay
    case picnic, lanterns, feast, fireside, traveller, rivalry

    var gathering: Bool { [.picnic, .lanterns, .feast, .fireside].contains(self) }
    var transfers: Bool { self == .share || self == .repay || self == .feast }
    var occasion: FamilyOccasion {
        switch self {
        case .share, .repay: return .help
        case .walk, .escort: return .stroll
        default: return .visit
        }
    }

    var reason: String {
        switch self {
        case .walk: return "a familiar face on the path"
        case .wave: return "a chance to meet a neighbour"
        case .tea: return "time for company"
        case .comfort: return "a recent loss"
        case .escort: return "a free hour with a child in their care"
        case .flowers: return "a moment with a partner"
        case .share: return "a portion to spare"
        case .repay: return "a remembered gift"
        case .picnic: return "the first blossoms of spring"
        case .lanterns: return "the summer lantern gathering"
        case .feast: return "a surplus to share at harvest"
        case .fireside: return "a warm place to gather in winter"
        case .traveller: return "a new arrival by airship"
        case .rivalry: return "a disappointing exchange"
        }
    }
}

struct StoryEvent: Codable, Equatable {
    let id, day, tick: Int
    let cast: [Int]
    let kind: StoryKind
    let learned: Bool
    let cause: Int?
    let street: Visit
    var sponsor: Int?
    var agreedFee: Int?
    var reason: String { kind.reason }

    enum CodingKeys: String, CodingKey {
        case sponsor = "a", agreedFee = "f"
        case id = "i", day = "d", tick = "t", cast = "p", kind = "k", learned = "l", cause = "c", street = "s"
    }
}

struct StoryProposal: Codable, Equatable {
    let kind: StoryKind
    let cast: [Int]
    var cause: Int? = nil
}
