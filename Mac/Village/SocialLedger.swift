/// A record of what each person has accepted over the watched calendar.
/// Nothing in this ledger advances while playback is suspended.
struct SocialLedger: Codable, Equatable {
    var commitments = [SocialCommitment]()
    var events = [CommitmentEvent]()
    var plans = [SocialPlan]()
    var relationships = [SocialTie]()
    var knowledge = [SocialFact]()
    var adaptive = true
    var learning = LearningLedger()
    var turns = [NegotiationTurn]()

    static let limit = 32
    static let hours = [7, 8, 11, 12, 13, 16, 17]
    static let day = ThoughtRecord.day
    static let half = NeighbourShift.midpoint

    func obligations(_ actor: Int) -> Int {
        commitments.reduce(0) { count, item in
            guard item.status.open else { return count }
            if item.involves(actor) || item.helper == actor { return count + 1 }
            // Count a requested substitution until it is declined or lapses.
            if item.blocker != nil, let lead = round(for: item), lead.helper == actor,
               [.delegate, .acceptTask, .requestFee, .payFee].contains(lead.stance) { return count + 1 }
            return count
        }
    }

    func appointment(at settlement: Int) -> SocialCommitment? {
        commitments.last { $0.due == settlement && ($0.status == .scheduled || $0.status == .kept) }
    }

    mutating func record(_ record: CognitionRecord, in state: VillageState) {
        if record.kind == .negotiation {
            negotiate(record, in: state)
            return
        }
        plan(record, in: state)
        guard record.kind.isConversation, let other = record.partner else { return }
        contact(record, other: other, line: state.lineage)
        learn(from: record, other: other, in: state)
        speak(record, other: other, in: state)
    }
}

enum CommitmentStatus: String, Codable, CaseIterable {
    case proposed, accepted, scheduled, deferred, kept, broken, declined, expired, departed

    var open: Bool { self == .proposed || self == .accepted || self == .scheduled || self == .deferred }
}

struct SocialCommitment: Codable, Equatable {
    // There can be at most one accepted decision at each tick.
    let id, actor, partner: Int
    let kind: StoryKind
    let stance: CognitionStance
    let evidence: Int?
    var status: CommitmentStatus = .proposed
    var updated: Int
    var due: Int?
    var attempts = 0
    var agreement: Int?
    var blocker: MeetingBlock?
    var terms: MeetingTerms?

    // A replacement supplier joins the arrangement only on unanimous
    // consent. Keep the two original signatories in the historical record.
    var cast: [Int] { [actor, partner] }
    var performers: [Int] { [helper ?? actor, partner] }
    var helper: Int? { terms?.helper }
    var street: Visit? { terms?.street }
    var fee: Int { terms?.fee ?? 0 }
    var shortened: Bool { terms?.shortened ?? false }
    var activity: StoryKind { shortened ? .wave : kind }
    func involves(_ person: Int) -> Bool { actor == person || partner == person }
}

struct CommitmentEvent: Codable, Equatable {
    let id, tick, actor, partner: Int
    let kind: StoryKind
    let status: CommitmentStatus
    let due: Int?
    var blocker: MeetingBlock?
    var terms: MeetingTerms?

    var helper: Int? { terms?.helper }
    var street: Visit? { terms?.street }
    var fee: Int { terms?.fee ?? 0 }
    var shortened: Bool { terms?.shortened ?? false }
    var activity: StoryKind { shortened ? .wave : kind }
}

enum PlanHorizon: String, Codable, CaseIterable {
    case today, week, season
}

struct SocialPlan: Codable, Equatable {
    let actor, tick: Int
    let aim: MindAim
    let horizon: PlanHorizon
    let target: Int?
    var progress = 0
    var last: Int
}

/// Directed even when both people were present at the same event.
struct SocialTie: Codable, Equatable {
    let actor, partner: Int
    var tick: Int
    var affection = 50, trust = 50, reliability = 50, respect = 50
    var gratitude = 0, resentment = 0, familiarity = 0, loyalty = 0
    var attraction = 0, compatibility = 0

    private enum CodingKeys: String, CodingKey {
        case actor = "a", partner = "b", tick = "t", affection = "f", trust = "u"
        case reliability = "r", respect = "s", gratitude = "g", resentment = "n"
        case familiarity = "m", loyalty = "l", attraction = "i", compatibility = "c"
    }
}

/// A witness tells a neighbour about another resident's public action.
/// A retelling keeps the same source event and loses confidence.
struct SocialFact: Codable, Equatable {
    let actor, source, subject, witness: Int
    let tick, origin, confidence: Int
    let kind: MindExperience
}
