/// A family appointment holds its actors for one hour. The post owns the
/// parcel and the next action, never a second set of residents or a clock.
enum PostAction: String, Codable, CaseIterable {
    case write, post, sort, read, reply, visit, book, feed, garden, sweep, shop, play, look, together
}

struct PostCall: Equatable, Codable {
    let action: PostAction
    let goal: Int?
    let letter: Int?
    let tick: Int
}

struct MailFlight: Equatable, Codable {
    let letter, start: Int
    let route: [Visit]
    let cargo: Bool
    let day: Int
}

enum MailPhase: String, Codable {
    case written, posted, sorted, flying, delivered, read, returned
}

struct Letter: Equatable, Codable {
    let id, goal, sender, recipient, day, start: Int
    let replyTo: Int?
    let cargo: Bool
    var phase = MailPhase.written
    var route = [Visit]()
    var carrier: Int?
    var origin: Visit

    enum CodingKeys: String, CodingKey {
        case id = "i", goal = "g", sender = "s", recipient = "r", day = "d", start = "t", replyTo = "q"
        case cargo = "c", phase = "p", route = "v", carrier = "a", origin = "o"
    }
}

enum PostStep: String, Codable {
    case chose, saved, wrote, posted, sorted, departed, delivered, read, replied, visited, finished, deferred, abandoned
}

struct PostRecord: Codable, Equatable {
    let goal, person, day, tick: Int
    let letter: Int?
    let street: Visit?
    let step: PostStep

    enum CodingKeys: String, CodingKey {
        case goal = "g", person = "p", day = "d", tick = "t", letter = "l", street = "s", step = "a"
    }
}

struct PostOffice: Equatable, Codable {
    var goals = [Ambition]()
    var letters = [Letter]()
    var log = [PostRecord]()
    var flight: MailFlight?
    var call: PostCall?
    var pending: GoalChoice?
    var next = 1
    var priorShift: Int?

    mutating func note(_ step: PostStep, _ goal: Int, _ person: Int, _ day: Int, _ tick: Int,
                       _ letter: Int? = nil, _ street: Visit? = nil) {
        log.append(PostRecord(goal: goal, person: person, day: day, tick: tick,
                              letter: letter, street: street, step: step))
        if log.count > 60 { log.removeFirst() }
    }
}
