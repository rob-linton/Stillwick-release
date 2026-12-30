/// A person keeps a permanent identity even after giving up a counter.
enum LifeTrade: String, CaseIterable, Codable {
    case apprentice, smith, baker, fruit, post, fisher, elder, child, merchant, tea
    case florist, carpenter, doctor, teacher, clockmaker, musician

    var isWork: Bool { self != .elder && self != .child }
}

enum LifeStage: String, Codable, CaseIterable {
    case infant, child, adolescent, adult, elder
    var grown: Bool { self == .adult || self == .elder }
}

struct Villager: Codable, Equatable {
    let id, birth: Int
    /// Repeated details travel with the person, including through a career change.
    let appearance: Int
    var accent: Int { id < 18 ? appearance % 16 : appearance / 16 }
    let sociability, generosity, curiosity: Int
    let lifespan: Int
    var lastDay = 0
    let parents, grandparents, greatGrandparents: [Int]
    var home: Int
    var trade: LifeTrade?
    var partner: Int?
    var marriedAt: Int?
    var familyEvent: Int?
    var guardian: Int?
    var carers = [Int]()
    var grievingUntil = 0
    var keepsakes = 1

    var studying: LifeTrade?
    var mentor: Int?
    var lessons = 0
    var lastLesson = -1
    var pendingLesson: Int?

    func age(on day: Int) -> Int { (day - birth) / 360 }
    func stage(on day: Int) -> LifeStage {
        switch age(on: day) {
        case ..<3: return .infant
        case ..<12: return .child
        case ..<18: return .adolescent
        case ..<65: return .adult
        default: return .elder
        }
    }

    /// Include adoptive kin and the guardians who raised each person. Even
    /// after leaving a household, former foster siblings cannot marry.
    func related(to other: Villager) -> Bool {
        let mine = [id] + parents + grandparents + greatGrandparents + carers
        let theirs = [other.id] + other.parents + other.grandparents + other.greatGrandparents + other.carers
        return mine.contains { theirs.contains($0) }
    }

    private enum CodingKeys: String, CodingKey {
        case id = "i", birth = "b", appearance = "a", sociability = "s", generosity = "g", curiosity = "c"
        case lifespan = "l", lastDay = "z", parents = "p", grandparents = "q", greatGrandparents = "r"
        case home = "h", trade = "t", partner = "m", marriedAt = "w", familyEvent = "j"
        case guardian = "u", carers = "v"
        case grievingUntil = "d", keepsakes = "k", studying = "f", mentor = "n", lessons = "e", lastLesson = "y"
        case pendingLesson = "x"
    }
}
