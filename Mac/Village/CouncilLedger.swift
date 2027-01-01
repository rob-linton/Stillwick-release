/// Public records never contain a household's private deliberation. Each
/// resident reads the same facts but supplies their own assessment.
enum CouncilMode: String, Codable {
    case off, memory, governance, beliefs, persuasion, amendments, history, compromise
    case reflection, archive, alternatives, inquiries, expertise, research
    var usesResearch: Bool { [.reflection, .archive, .alternatives, .inquiries, .expertise, .research].contains(self) }
    var usesReflection: Bool { self == .reflection || self == .research }
    var usesArchive: Bool { self == .archive || self == .research }
    var usesAlternatives: Bool { self == .alternatives || self == .research }
    var usesInquiries: Bool { self == .inquiries || self == .research }
    var usesExpertise: Bool { self == .expertise || self == .research }
    var hasCouncil: Bool { self != .off && self != .memory }
    var usesBeliefs: Bool { hasCouncil && self != .governance }
    var usesPersuasion: Bool { usesBeliefs && self != .beliefs }
    var usesAmendments: Bool { self == .amendments || self == .compromise || usesResearch }
    var usesHistory: Bool { self == .history || self == .compromise || usesResearch }
}

struct VillageCouncil: Codable, Equatable {
    var mode: CouncilMode
    var outlook: PoliticalMemory?
    var inquiries: InquiryLedger?
    var research: ResearchLedger?
    var seats = [CouncilSeat]()
    var motion: CouncilMotion?
    var term: CouncilTerm?
    var reviews = [CouncilReview]()
    var events = [CouncilEvent]()
    var today = CouncilDay(day: 0)
    var history = [CouncilDay]()
    var assembly: AssemblyCall?
    var lastAssembly: Int?
    var lastAssemblyEvent: Int?
    var revision = 0
    var lastTurn: Int?
    var next = 1
    var lastNominated: Int?
    var lastDebate: Int?
    var lastChallenge: Int?
    var predecessor: PlacePerson?
    var policy: CouncilPolicy? { simulated ? alternative : term?.policy }
    var condition: CouncilCondition? { simulated ? variant : term?.condition }
    private var variant: CouncilCondition?
    private var simulated = false
    private var alternative: CouncilPolicy?
    var forecastStart: Int?
    var projection: Bool { simulated }

    init(mode: CouncilMode = .research) { self.mode = mode }

    /// Only for disposable comparisons. A private simulation cannot pass
    /// ledger validation and become a real save or a screen presentation.
    mutating func simulate(_ hypothetical: CouncilPolicy?, condition: CouncilCondition? = nil) {
        simulated = true
        alternative = hypothetical
        variant = hypothetical == nil ? nil : condition
    }
}

struct CouncilSeat: Equatable, Codable {
    let person: PlacePerson
    let elected, expires: Int
    var confidence: Int
    let backers: [PlacePerson]
    let id: Int
}

struct CouncilMotion: Equatable, Codable {
    enum Kind: String, Codable { case nomination, election, challenge, policy, repeal }
    let id, opened: Int
    var kind: Kind
    let sponsor: PlacePerson
    let candidate: PlacePerson?
    let policy: CouncilPolicy?
    var supporters = [PlacePerson]()
    var opponents = [PlacePerson]()
    var reconsidered = [Int]()
    var hasModel = false
    var target = 0
    var projection: CouncilProjection?
    var talks: CouncilTalks?
    var title: String {
        switch kind {
        case .nomination: return "Nominate " + (candidate?.name ?? "a neighbour")
        case .election: return "Elect " + (candidate?.name ?? "a neighbour")
        case .challenge: return "Recall " + (candidate?.name ?? "a representative")
        case .policy: return policy?.title ?? "Public work"
        case .repeal: return "End " + (policy?.title.lowercased() ?? "the rule")
        }
    }
}

struct CouncilTerm: Equatable, Codable {
    let policy: CouncilPolicy
    let sponsor: PlacePerson
    let started, reviewDay: Int
    let supporters, opponents: [PlacePerson]
    let target: Int
    let id: Int
    let hasModel: Bool
    var projection: CouncilProjection?
    var talks: CouncilTalks?
    var forecast: String { policy.forecast(target, days: condition?.days ?? 3) }
}

struct CouncilReview: Equatable, Codable {
    let term: CouncilTerm
    let tick: Int
    let outcome: String
    let success: Bool
}

enum CouncilEventKind: String, Codable {
    case vote, argument, election, succession, enacted, review, departure
    case amendment, question, answer, abstention
}

struct CouncilEvent: Equatable, Codable {
    let id, tick: Int
    let actor: PlacePerson
    let kind: CouncilEventKind
    let action, note: String
    var policy: CouncilPolicy?
    var partner: Int?
    var source = "Village"
    var options = [String]()
    var choice: CouncilChoice?
    var revision: Int?
    var changed = false
    var tally: String?
    var argument: PolicyArgument?
    var hasModel = false
    var condition: CouncilCondition?
    var summary: String { "\(actor.name) \(action)" }
    private enum CodingKeys: String, CodingKey {
        case id = "i", tick = "t", actor = "a", kind = "k", action = "v", note = "n", policy = "p"
        case partner = "b", source = "m", options = "o", choice = "c", revision = "r", changed = "h", hasModel = "l", tally = "f", argument = "u"
        case condition = "d"
    }
}
