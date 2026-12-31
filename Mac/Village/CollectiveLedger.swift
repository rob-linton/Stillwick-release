/// The worker chooses only a verb. The site, its price, the other people
/// and the timetable belong to the village and are never parsed from prose.
enum CollectiveChoice: String, Codable, CaseIterable {
    case propose, back, object, fund, supply, work, withdraw, wait
    case postpone, agree, decline

    var label: String {
        switch self {
        case .propose: return "Propose the work"
        case .back: return "Support the plan"
        case .object: return "Oppose it"
        case .fund: return "Pledge one coin"
        case .supply: return "Order materials for one coin"
        case .work: return "Volunteer for the work"
        case .withdraw: return "Withdraw support"
        case .wait: return "Wait"
        case .postpone: return "Request one more day"
        case .agree: return "Accept the later order"
        case .decline: return "Decline the delay"
        }
    }
}

struct CollectiveIssue: Equatable {
    let id, partner, revision: Int
    let choices: [CollectiveChoice]
    let context, topic: String
    let priority: Int
    let project: CollectiveProject
}

struct CollectiveCall: Equatable, Codable {
    let id: Int
    let kind: PlaceKind
    let street: Visit
    let start: Int
    let cast: [Int]
    var dissenters = [Int]()
}

enum CollectiveStatus: String, Codable {
    case debating, approved, completed, failed
    var active: Bool { self == .debating || self == .approved }
}

struct CollectiveProject: Codable, Equatable {
    let id: Int
    let kind: PlaceKind
    let street: Visit
    let leader: PlacePerson
    let opened: Int
    var updated: Int
    let reason: String
    var status: CollectiveStatus = .debating
    var supporters = [PlacePerson]()
    var opponents = [PlacePerson]()
    var funders = [PlacePerson]()
    var suppliers = [PlacePerson]()
    var workers = [PlacePerson]()
    // Consent follows the exact household that made the offer. A move
    // or marriage cannot transfer that consent to a different purse.
    var pledgedHomes = [Int: Int]()

    mutating func release(_ donor: PlacePerson) {
        if request == donor { request = nil }
        pledgedHomes[donor.id] = nil
        funders.removeAll { $0 == donor }
        suppliers.removeAll { $0 == donor }
    }
    let repair: Bool
    var dedication: PlacePerson?
    var inspected: Int?
    var authorised: Int?
    var reimbursed: Bool?
    var request: PlacePerson?
    var requested: Int?
    var earliestDay: Int?
    var model = false
    var shifts = 0
    var revision = 0

    var shortage: String {
        switch status {
        case .completed: return "Work complete"
        case .failed: return "Plan closed"
        case .approved: return workers.isEmpty ? "Needs a new volunteer" : "Waiting for a free shift"
        case .debating: break
        }
        if let request { return "Waiting for a reply to \(request.name)’s delay request" }
        if supporters.count < 3 || supporters.count <= opponents.count { return "Needs a majority and three supporters" }
        if workers.isEmpty { return "Needs a craftsperson" }
        if !repair && funders.isEmpty { return "Needs a coin for the work" }
        if suppliers.isEmpty { return "Needs materials" }
        if inspected == nil { return "Needs a site meeting" }
        if let earliestDay { return "Order from watched day \(earliestDay)" }
        return "Awaiting the next work day"
    }
}

struct CollectiveEvent: Codable, Equatable {
    let id, tick: Int
    let actor: PlacePerson
    let kind: PlaceKind
    let street: Visit
    let action, note, source: String
    let options: [String]
    let hasModel: Bool
    var choice: CollectiveChoice?
    var revision: Int?
    var partner: Int?
    var tally: String?

    var summary: String { "\(actor.name) \(action) · \(kind.title)" }

    private enum CodingKeys: String, CodingKey {
        case id = "i", tick = "t", actor = "a", kind = "k", street = "s"
        case action = "v", note = "n", source = "m", options = "o", hasModel = "l"
        case choice = "c", revision = "r", partner = "p", tally = "f"
    }
}

struct CollectiveLedger: Codable, Equatable {
    static let capacity = 10, history = 48
    var enabled = true
    var projects = [CollectiveProject]()
    var events = [CollectiveEvent]()
    var call: CollectiveCall?
    var next = 1
    var lastTurn: Int?

    /// A short public memory. A refusal has no personal penalty.
    func reputation(_ person: Int) -> Int {
        let total = projects.reduce(0) { result, project in
            guard project.leader.id == person else { return result }
            switch project.status {
            case .completed: return result + 2
            case .failed: return result - 1
            default: return result
            }
        }
        return min(10, max(-10, total))
    }
}
