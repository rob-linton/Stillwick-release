enum AmbitionKind: String, Codable, CaseIterable {
    case tackle, garden, concert, teach, learn, reunion, bench, care

    var price: Int {
        switch self {
        case .tackle, .bench: return 2
        case .garden, .concert: return 1
        default: return 0
        }
    }
}

enum GoalStatus: String, Codable {
    case planned, waiting, answered, fulfilled, abandoned
    var active: Bool { self != .fulfilled && self != .abandoned }
}

struct Ambition: Equatable, Codable {
    let id, owner, partner, day, start: Int
    let kind: AmbitionKind
    let learned: Bool
    var status = GoalStatus.planned
    var attempts = 0
    var cost: Int { kind.price }

    enum CodingKeys: String, CodingKey {
        case id = "i", owner = "o", partner = "p", day = "d", start = "t"
        case kind = "k", learned = "l", status = "s", attempts = "a"
    }
}

struct GoalChoice: Codable, Equatable {
    let revision, label: Int
}
