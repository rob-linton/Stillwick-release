import Foundation

/// Keep only references from the same snapshot. A second letter between
/// two people is evidence of a reply only if it names the first letter.
extension JournalBook {
    func intentions(of resident: Int? = nil) -> [Ambition] {
        state.post.goals.reversed().filter {
            resident == nil || $0.owner == resident || $0.partner == resident
        }
    }

    func correspondence(for goal: Int) -> [Letter] {
        state.post.letters.filter { $0.goal == goal }
    }

    func original(of reply: Letter) -> Letter? {
        guard let id = reply.replyTo else { return nil }
        return state.post.letters.first {
            $0.id == id && $0.goal == reply.goal && $0.sender == reply.recipient &&
            $0.recipient == reply.sender && $0.start < reply.start
        }
    }

    func records(for goal: Int, letter: Int? = nil) -> [PostRecord] {
        state.post.log.filter { $0.goal == goal && (letter == nil || $0.letter == letter) }
    }

    /// Order by the latest recorded step. Goals with no surviving records
    /// are still identifiable from the opening tick on the saved intention.
    var morningStories: [Ambition] {
        let steps = state.post.log.reduce(into: [Int: Int]()) { $0[$1.goal] = $1.tick }
        return state.post.goals.sorted {
            (steps[$0.id] ?? $0.start, $0.id) > (steps[$1.id] ?? $1.start, $1.id)
        }
    }

    func wish(_ goal: Ambition) -> String {
        goal.kind.wish(name(goal.owner), name(goal.partner))
    }

    static func stamp(_ day: Int, _ tick: Int) -> String {
        let time = VillageDate(ticks: tick)
        return date(day) + String(format: "  ·  %02d:%02d", time.hour, time.minute)
    }

    func report(_ fact: PostRecord, goal: Ambition) -> String {
        let actor = name(fact.person)
        let mail = state.post.letters.first { $0.id == fact.letter && $0.goal == fact.goal }
        let addressee = mail.map { name($0.recipient) }
        let sender = mail.map { name($0.sender) }
        switch fact.step {
        case .chose: return wish(goal)
        case .saved: return "\(actor)’s household had enough to cover the cost."
        case .wrote: return "\(actor) wrote a letter" + (addressee.map { " to \($0)." } ?? ".")
        case .posted: return "\(actor) posted the \(mail?.mailKind.lowercased() ?? "mail")."
        case .sorted: return "\(actor) sorted the mail."
        case .departed: return mail?.cargo == true ? "The cargo airship took off." : "The post boat took off."
        case .delivered: return "The \(mail?.mailKind.lowercased() ?? "mail") arrived" +
            (addressee.map { " for \($0)." } ?? ".")
        case .read:
            let item = mail?.cargo == true ? "opened the parcel" : "read the letter"
            return "\(actor) \(item)" + (sender.map { " from \($0)." } ?? ".")
        case .replied:
            if mail?.cargo == true { return "\(actor) packed a parcel" + (addressee.map { " for \($0)." } ?? ".") }
            return "\(actor) wrote a reply" + (addressee.map { " to \($0)." } ?? ".")
        case .visited: return "\(name(goal.owner)) and \(name(goal.partner)) met in person."
        case .finished:
            guard goal.cost > 0 else { return "\(name(goal.owner)) fulfilled the plan." }
            let amount = "\(goal.cost) \(goal.cost == 1 ? "credit" : "credits")"
            return "\(name(goal.owner))’s household paid \(amount)."
        case .deferred: return "\(name(goal.owner))’s plan stayed open overnight."
        case .abandoned: return "\(name(goal.owner))’s plan ended before it was fulfilled."
        }
    }
}
