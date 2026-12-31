/// A motion can carry at most one condition. Every condition changes
/// the simulation, including in a disposable copy used for forecasting.
enum CouncilCondition: String, Codable, CaseIterable, Sendable {
    case emergency, meals, winter, earlyReview

    var title: String {
        switch self {
        case .emergency: return "Closed sites first"
        case .meals: return "Four coins after meals"
        case .winter: return "Autumn and winter only"
        case .earlyReview: return "Review after two days"
        }
    }

    var effect: String {
        switch self {
        case .emergency: return "Give a closed site precedence over the usual priority bonus."
        case .meals: return "Only take a pledge if the family can keep four coins after meals."
        case .winter: return "Apply the rule only in autumn and winter."
        case .earlyReview: return "End the trial and review results after two full days instead of three."
        }
    }

    var cost: String {
        switch self {
        case .emergency: return "A street awaiting its turn could lose the cart."
        case .meals: return "Some willing homes may have to withdraw."
        case .winter: return "The rule cannot help during spring or summer."
        case .earlyReview: return "The village will have less time to learn from the trial."
        }
    }

    var days: Int { self == .earlyReview ? 2 : 3 }

    func permits(_ policy: CouncilPolicy) -> Bool {
        !(self == .emergency && policy == .emergency ||
          self == .meals && policy == .thrift ||
          self == .winter && policy == .winter)
    }

    var choice: CouncilChoice {
        switch self {
        case .emergency: return .amendEmergency
        case .meals: return .amendMeals
        case .winter: return .amendWinter
        case .earlyReview: return .amendReview
        }
    }
}

struct CouncilAmendment: Equatable, Codable {
    let mover: PlacePerson
    let condition: CouncilCondition
    let offered, deadline: Int
    let supporters, opponents: [PlacePerson]
    var decided: Int?
    var accepted: Bool?
    var projection: CouncilProjection?
    var pending: Bool { decided == nil }
}

struct CouncilQuestion: Equatable, Codable {
    enum Kind: String, Codable, CaseIterable {
        case evidence, cost, dissent
        var title: String {
            switch self {
            case .evidence: return "Check access to public sites"
            case .cost: return "Check who can afford the work"
            case .dissent: return "Hear another resident’s view"
            }
        }
    }
    let asker: PlacePerson
    let kind: Kind
    let tick, deadline: Int
    var answered: Int?
    var reply: String?
    var witness: PlacePerson?
    var followUp: CouncilChoice?
    var followedAt: Int?
    var change: Int?
}

/// Optional on older motions and terms. Original positions stay with the
/// suggested change. Only fresh votes count on an amended motion.
struct CouncilTalks: Equatable, Codable {
    var amendment: CouncilAmendment?
    var questions = [CouncilQuestion]()
    var abstainers = [PlacePerson]()
}

protocol NegotiatedRule {
    var talks: CouncilTalks? { get }
}

extension NegotiatedRule {
    var amendment: CouncilAmendment? { talks?.amendment }
    var condition: CouncilCondition? { amendment?.accepted == true ? amendment?.condition : nil }
    var questions: [CouncilQuestion] { talks?.questions ?? [] }
    var awaiting: [CouncilQuestion] { questions.filter { $0.answered == nil } }
    var abstainers: [PlacePerson] { talks?.abstainers ?? [] }
    var termsNote: String { condition.map { " " + $0.effect } ?? "" }
}

extension CouncilMotion: NegotiatedRule {}
extension CouncilTerm: NegotiatedRule {}

extension CouncilChoice {
    var condition: CouncilCondition? {
        switch self {
        case .amendEmergency: return .emergency
        case .amendMeals: return .meals
        case .amendWinter: return .winter
        case .amendReview: return .earlyReview
        default: return nil
        }
    }

    var question: CouncilQuestion.Kind? {
        switch self {
        case .askEvidence: return .evidence
        case .askCost: return .cost
        case .askDissent: return .dissent
        default: return nil
        }
    }
}
