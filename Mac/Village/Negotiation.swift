/// Only the accepting turn can change these terms. A refusal or a lost
/// reply leaves the last appointment in force.
struct MeetingTerms: Codable, Equatable {
    let confirmed: Int
    let street: Visit?
    let helper: Int?
    let fee: Int
    let shortened: Bool
}

enum MeetingBlock: String, Codable {
    case absentStreet, occupied, project, post, ceremony, lesson, sunset
    case shift, repair, household, portion, full, fee, withdrawal, missed

    var text: String {
        switch self {
        case .absentStreet: return "the street was out of view"
        case .occupied: return "another visit took priority"
        case .project: return "a village project took priority"
        case .post: return "the post needed the hour"
        case .ceremony: return "a family occasion took priority"
        case .lesson: return "a lesson took priority"
        case .sunset: return "it would be dark before they met"
        case .shift: return "a work shift took priority"
        case .repair: return "a repair took priority"
        case .household: return "the arrangement needs separate households"
        case .portion: return "there was no spare portion"
        case .full: return "there was no room for a portion"
        case .fee: return "the agreed coin was unavailable"
        case .withdrawal: return "the offer was withdrawn"
        case .missed: return "the meeting fell through"
        }
    }
}

struct NegotiationIssue: Equatable, Sendable {
    let id, partner: Int
    let choices: [CognitionStance]
    let context, topic: String
    let priority: Int
    // Fixed before inference. Never parse a time, price or name from prose.
    let due: Int?
    let street: Visit?
    let helper: Int?
}

/// Each round starts with one blocked appointment. The original decision,
/// blocker, and each independent reply stay distinguishable across restarts.
struct NegotiationTurn: Codable, Equatable {
    let id, tick, trigger, actor, partner: Int
    let stance: CognitionStance
    let choices: [CognitionStance]
    let blocker: MeetingBlock
    let due: Int?
    let street: Visit?
    let helper: Int?
    let fee: Int
    let shortened: Bool

    var detail: String {
        switch stance {
        case .reschedule: return "suggested a different time"
        case .relocate: return "suggested a different street"
        case .shorten: return "suggested a brief greeting instead"
        case .delegate: return "asked a neighbour to bring food"
        case .acceptTask: return "offered a spare portion for free"
        case .requestFee: return "asked for one coin on delivery"
        case .payFee: return "agreed to pay one coin on delivery"
        case .agree: return "accepted the revised arrangement"
        case .withdraw: return helper == nil ? "called off the arrangement" : "declined the substitution"
        case .apologise: return "offered an apology"
        case .forgive: return "accepted the apology"
        case .distance: return "chose to keep some distance"
        case .wait: return "kept the existing plan"
        default: return ""
        }
    }
}

/// Keep the current decoder strict. Only a schema 12 village can omit
/// all the adaptation tables without losing evidence of an active bargain.
struct Society12: Decodable {
    let commitments: [SocialCommitment]
    let events: [CommitmentEvent]
    let plans: [SocialPlan]
    let relationships: [SocialTie]
    let knowledge: [SocialFact]

    var ledger: SocialLedger {
        SocialLedger(commitments: commitments, events: events, plans: plans,
                     relationships: relationships, knowledge: knowledge)
    }
}
