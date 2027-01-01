/// The request, evidence and response have one reference number independent
/// of any later vote. Keep the public record, never a model's private draft.
struct InquiryLedger: Codable, Equatable {
    var active: PublicInquiry?
    var closed = [PublicInquiry]()
    var events = [InquiryEvent]()
    var expertise = [EarnedExpertise]()
    var lastReview: Int?

    mutating func append(_ event: InquiryEvent) {
        if events.count == 32 { events.removeFirst() }
        events.append(event)
    }

    mutating func archive(_ item: PublicInquiry, at tick: Int) {
        var file = item
        file.updated = tick
        file.archived = tick
        if closed.count == 10 { closed.removeFirst() }
        closed.append(file)
        active = nil
    }
}

struct PublicInquiry: Equatable, Codable {
    enum Phase: String, Codable {
        case petition, commissioned, inspected, researched, assessed, collecting
        case recommended, listed, voting, trial, teaching, dismissed
    }

    let id, opened: Int
    let reporter: PlacePerson
    let subject: InquirySubject
    let policy: CouncilPolicy
    let before: Int
    var phase = Phase.petition
    var updated: Int
    var investigator, witness: PlacePerson?
    var sources = 1, repeated = 0
    var extended = false
    var after: Int?
    var finding, result: String?
    var law: Int?
    var succeeded: Bool?
    var archived: Int?

    var status: String {
        if archived != nil { return "Closed" }
        switch phase {
        case .petition: return "Awaiting a second voice"
        case .commissioned: return "Inquiry commissioned"
        case .inspected: return "Evidence gathered"
        case .researched: return "Public record checked"
        case .collecting: return "Consulting another witness"
        case .assessed: return "Awaiting findings"
        case .recommended: return "Recommendation prepared"
        case .listed: return "On the council agenda"
        case .voting: return "Awaiting a vote"
        case .trial: return "Measuring the remedy"
        case .teaching: return "Passing on the result"
        case .dismissed: return "Closed"
        }
    }
}

struct InquiryEvent: Codable, Equatable {
    enum Kind: String, Codable, CaseIterable {
        case request, opening, inspection, archive, assessment, finding, correction, lesson, dismissal, outcome
        var title: String {
            switch self {
            case .request: return "Inquiry requested"
            case .opening: return "Public inquiry"
            case .inspection: return "Inspection"
            case .archive: return "Archive search"
            case .assessment: return "Independent assessment"
            case .finding: return "Findings"
            case .correction: return "Revised agenda"
            case .lesson: return "Lesson passed on"
            case .dismissal: return "Inquiry closed"
            case .outcome: return "Outcome"
            }
        }
    }

    let id, tick: Int
    let actor: PlacePerson
    let peer: PlacePerson?
    let policy: CouncilPolicy
    let kind: Kind
    let subject: InquirySubject
    let note, source: String
    var street: Visit?
    var before, after: Int?
    var summary: String { "\(actor.name) · \(note)" }

    private enum CodingKeys: String, CodingKey {
        case id = "i", tick = "t", actor = "a", peer = "p", policy = "l", kind = "k"
        case subject = "s", note = "n", source = "m", street = "v", before = "b", after = "r"
    }
}
