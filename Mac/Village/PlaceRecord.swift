enum PlaceKind: String, CaseIterable, Codable {
    case bench, garden, clock, library, tree, pier, bakery, festival

    var trade: LifeTrade {
        switch self {
        case .bench: return .carpenter
        case .garden, .tree: return .florist
        case .clock: return .clockmaker
        case .library: return .teacher
        case .pier: return .fisher
        case .bakery: return .baker
        case .festival: return .musician
        }
    }

    var title: String {
        switch self {
        case .bench: return "Riverside bench"
        case .garden: return "Flower garden"
        case .clock: return "Village clock"
        case .library: return "Little library"
        case .tree: return "Memorial tree"
        case .pier: return "Fishing pier"
        case .bakery: return "Bakery sign"
        case .festival: return "Lantern festival"
        }
    }
}

enum PlaceAction: String, Codable, CaseIterable {
    case prepare, build, finish, tend, repair, visit, celebrate
}

struct PlaceCall: Codable, Equatable {
    let site: Int
    let kind: PlaceKind
    let action: PlaceAction
    let street: Visit
    let start: Int
}

struct PlacePerson: Codable, Equatable {
    let id, look: Int
    init(id: Int, look: Int) { self.id = id; self.look = look }
    init(_ villager: Villager) { id = villager.id; look = villager.appearance }
    var name: String { Villager.name(id: id, appearance: look) }
    private enum CodingKeys: String, CodingKey { case id = "i", look = "a" }
}

/// The permanent address is independent of who currently owns the counter.
/// Keep the founder's identity even when the corresponding letter expires.
struct PlaceRecord: Codable, Equatable {
    let id: Int
    let kind: PlaceKind
    let street: Visit
    var progress = 0, age = 0, wear = 0
    var lit = false
    let founder: PlacePerson
    let day: Int
    let start: Int
    var dedication: PlacePerson?
    var custodian: PlacePerson?
    var predecessor: PlacePerson?
    var contributors: [PlacePerson] = []
    var letter: Int?
    var supplies = 0
    var completed: Int?
    var visits = 0, repairs = 0, transfers = 0
    var last = 0, conditionDay = 0
    var built: Bool { progress == 3 }

    private enum CodingKeys: String, CodingKey {
        case id = "i", kind = "k", street = "s", progress = "p", age = "a", wear = "w", lit = "l"
        case founder = "f", day = "d", start = "t", dedication = "m", custodian = "c", predecessor = "b"
        case contributors = "o", letter = "r", supplies = "u", completed = "e", visits = "v", repairs = "h"
        case transfers = "n", last = "z", conditionDay = "y"
    }
}

struct VillagePlaces: Codable, Equatable {
    var sites = [PlaceRecord]()
    var call: PlaceCall?
    var memories = [PlaceMemory]()
    var pending: PlaceChoice?
    var lastVisit: PlaceDecision?
    var settledThrough = 0
}
