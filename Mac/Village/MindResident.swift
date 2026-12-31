/// Stable birth IDs, not job titles, key a resident's private experience.
struct ResidentMind: Equatable, Codable {
    let person: Int
    let traits: MindTraits
    var values: MindValues
    var emotions = MindEmotions()
    var memories = [MindMemory]()
    var beliefs = [MindBelief]()
    var intention: MindIntention
    var reflections = 0
    var practice = PracticalMemory()

    init(_ resident: Villager, day: Int, seed: UInt64) {
        person = resident.id
        traits = MindTraits(resident, seed: seed)
        values = MindValues(traits)
        let aim: MindAim
        if !resident.stage(on: day).grown { aim = .learn }
        else if traits.caution > 75 { aim = .provide }
        else if traits.generosity > 75 { aim = .support }
        else if traits.sociability > 65 { aim = .connect }
        else { aim = traits.ambition > traits.curiosity ? .create : .learn }
        intention = MindIntention(kind: aim, since: day)
    }

    func belief(about id: Int) -> MindBelief? { beliefs.first { $0.other == id } }

    private enum CodingKeys: String, CodingKey {
        case person = "i", traits = "t", values = "v", emotions = "e"
        case memories = "m", beliefs = "b", intention = "a", reflections = "r", practice = "p"
    }
}

struct MindTraits: Equatable, Codable {
    let generosity, sociability, curiosity, loyalty, caution, ambition: Int

    init(generosity: Int, sociability: Int, curiosity: Int, loyalty: Int, caution: Int, ambition: Int) {
        self.generosity = generosity
        self.sociability = sociability
        self.curiosity = curiosity
        self.loyalty = loyalty
        self.caution = caution
        self.ambition = ambition
    }

    init(_ resident: Villager, seed: UInt64) {
        // Neither admission nor an upgrade consumes a draw from the village.
        var random = VillageRandom(seed: seed ^ (UInt64(truncatingIfNeeded: resident.id) &* 0x9e3779b97f4a7c15))
        generosity = resident.generosity * 10
        sociability = resident.sociability * 10
        curiosity = resident.curiosity * 10
        loyalty = 20 + random.choose(81)
        caution = 15 + random.choose(81)
        ambition = 20 + random.choose(81)
    }

    private enum CodingKeys: String, CodingKey {
        case generosity = "g", sociability = "s", curiosity = "c", loyalty = "l", caution = "r", ambition = "a"
    }
}

struct MindValues: Equatable, Codable {
    var family, security, friendship, community, mastery: Int

    init(_ traits: MindTraits) {
        family = (traits.loyalty + traits.generosity) / 2
        security = traits.caution
        friendship = (traits.sociability + traits.loyalty) / 2
        community = (traits.generosity + traits.sociability) / 2
        mastery = (traits.ambition + traits.curiosity) / 2
    }

    private enum CodingKeys: String, CodingKey {
        case family = "f", security = "s", friendship = "a", community = "c", mastery = "m"
    }
}

struct MindEmotions: Equatable, Codable {
    var joy = 50, loneliness = 15, worry = 15, grief = 0, satisfaction = 50, frustration = 0

    private enum CodingKeys: String, CodingKey {
        case joy = "j", loneliness = "l", worry = "w", grief = "g", satisfaction = "s", frustration = "f"
    }
}

enum MindAim: String, CaseIterable, Codable {
    case provide, connect, learn, support, create

    var title: String {
        switch self {
        case .provide: return "Provide for the household"
        case .connect: return "Build a friendship"
        case .learn: return "Learn a skill"
        case .support: return "Help a neighbour"
        case .create: return "Make something for the village"
        }
    }
}

struct MindIntention: Equatable, Codable {
    let kind: MindAim
    let since: Int
    var target: Int?
    var progress = 0
    var stalled = 0

    private enum CodingKeys: String, CodingKey {
        case kind = "k", since = "s", target = "t", progress = "p", stalled = "d"
    }
}

enum MindExperience: String, Codable, CaseIterable {
    case received, gave, company, rivalry, promise, fulfilled, setback, loss, lesson, shortage, place

    var title: String {
        switch self {
        case .received: return "Received help"
        case .gave: return "Gave help"
        case .company: return "Spent time together"
        case .rivalry: return "Disappointing exchange"
        case .promise: return "Made a plan"
        case .fulfilled: return "Fulfilled a plan"
        case .setback: return "Plan fell through"
        case .loss: return "Lost someone close"
        case .lesson: return "Shared a lesson"
        case .shortage: return "Low household provisions"
        case .place: return "Visited a village project"
        }
    }
}

struct MindMemory: Codable, Equatable {
    let kind: MindExperience
    let other: Int?
    let day, tick: Int
    var strength, confidence, count: Int
    var site: Int?
    var purpose: MindAim?
    private enum CodingKeys: String, CodingKey {
        case kind = "k", other = "o", day = "d", tick = "t", strength = "s", confidence = "c", count = "n", site = "p", purpose = "a"
    }
}

struct MindBelief: Codable, Equatable {
    let other: Int
    var day: Int
    var trust = 50, need = 50, confidence = 0, error = 0, count = 0

    private enum CodingKeys: String, CodingKey {
        case other = "o", day = "d", trust = "t", need = "n", confidence = "c", error = "e", count = "x"
    }
}
