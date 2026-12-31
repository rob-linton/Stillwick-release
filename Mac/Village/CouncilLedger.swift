/// Public records never contain a household's private deliberation. Each
/// resident reads the same facts but supplies their own assessment.
enum CouncilMode: String, Codable { case off, memory, governance }

struct VillageCouncil: Codable, Equatable {
    let mode: CouncilMode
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
    private var simulated = false
    private var alternative: CouncilPolicy?
    var forecastStart: Int?
    var projection: Bool { simulated }

    init(mode: CouncilMode = .governance) { self.mode = mode }

    /// Only for disposable comparisons. A private simulation cannot pass
    /// ledger validation and become a real save or a screen presentation.
    mutating func simulate(_ hypothetical: CouncilPolicy?) {
        simulated = true
        alternative = hypothetical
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
    var forecast: String { policy.forecast(target) }
}

struct CouncilReview: Equatable, Codable {
    let term: CouncilTerm
    let tick: Int
    let outcome: String
    let success: Bool
}

enum CouncilEventKind: String, Codable {
    case vote, argument, election, succession, enacted, review, departure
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
    var summary: String { "\(actor.name) \(action)" }
    private enum CodingKeys: String, CodingKey {
        case id = "i", tick = "t", actor = "a", kind = "k", action = "v", note = "n", policy = "p"
        case partner = "b", source = "m", options = "o", choice = "c", revision = "r", changed = "h", hasModel = "l", tally = "f", argument = "u"
    }
}
