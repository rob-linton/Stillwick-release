import Foundation

/// A social encounter and a family milestone can have the same integer ID.
enum JournalEntry: Identifiable {
    case milestone(LifeEvent), encounter(StoryEvent)

    var id: String {
        switch self {
        case .milestone(let event): return "family-\(event.id)"
        case .encounter(let event): return "meeting-\(event.id)"
        }
    }

    var day: Int {
        switch self {
        case .milestone(let event): return event.day
        case .encounter(let event): return event.day
        }
    }

    /// The register is newest first and the encounters are oldest first.
    /// On the same date a meeting follows the midnight family crossing.
    static func merge(_ milestones: [LifeEvent], _ stories: [StoryEvent]) -> [Self] {
        var remaining = stories
        var result = [Self]()
        for milestone in milestones {
            while let story = remaining.last, story.day >= milestone.day {
                result.append(.encounter(story))
                remaining.removeLast()
            }
            result.append(.milestone(milestone))
        }
        result += remaining.reversed().map(Self.encounter)
        return result
    }
}

enum JournalFilter: String, CaseIterable {
    case all = "All entries", help = "Favours", gatherings = "Gatherings", social = "All encounters", family = "Family milestones"

    func includes(_ row: JournalEntry) -> Bool {
        if self == .all { return true }
        guard case .encounter(let event) = row else { return self == .family }
        switch self {
        case .help: return event.kind.transfers
        case .gatherings: return event.kind.gathering || event.kind == .traveller
        case .social: return true
        default: return false
        }
    }
}

extension StoryEvent {
    var source: String {
        if sponsor != nil { return "Agreed delivery" }
        return learned ? "On-device model" : "Village rules"
    }

    var dateline: String {
        let time = VillageDate(ticks: tick)
        return JournalBook.date(day) + String(format: "  ·  %02d:%02d  ·  ", time.hour, time.minute)
            + street.panel.rawValue
    }
}

extension JournalBook {
    /// Resolve the saved cause only if the donor was the recipient of
    /// the earlier transfer. At a feast only the first guest took food.
    func earlierGift(_ event: StoryEvent) -> StoryEvent? {
        guard event.kind == .repay || event.kind == .share,
              let cause = event.cause, event.cast.count == 2 else { return nil }
        return state.stories.history.first {
            $0.id == cause && $0.day < event.day && $0.kind.transfers && $0.cast.count >= 2
                && $0.cast[1] == event.cast[0] && ($0.cast[0] == event.cast[1]) == (event.kind == .repay)
        }
    }

    /// Follow only recorded links. Strictly decreasing dates cap the walk
    /// at the size of the retained history, even for a repeated pair.
    func giftTrail(endingAt event: StoryEvent) -> [StoryEvent] {
        guard event.kind.transfers else { return [] }
        var trail = [event]
        while let last = trail.last, let preceding = earlierGift(last) { trail.append(preceding) }
        return trail.reversed()
    }

    func story(_ event: StoryEvent) -> String {
        let people = event.cast.map(name)
        guard people.count >= 2 else { return "The names for this visit are incomplete." }
        let a = people[0], b = people[1]
        let group = people.dropLast().joined(separator: ", ") + " and " + people[people.count - 1]
        switch event.kind {
        case .walk: return "\(a) and \(b) took a walk together."
        case .wave: return "\(a) waved to \(b)."
        case .tea: return "\(a) and \(b) sat down for tea."
        case .comfort: return "\(a) kept \(b) company during a time of mourning."
        case .escort: return "\(a) accompanied \(b) on an outing."
        case .flowers: return "\(a) brought flowers to \(b)."
        case .share:
            if let id = event.sponsor {
                let paid = event.agreedFee == 1 ? " \(name(id)) paid \(a) one coin." : ""
                return "\(a) brought \(b) the food \(name(id)) had promised.\(paid)"
            }
            if let first = earlierGift(event) {
                return "On \(Self.date(first.day)), \(name(first.cast[0])) shared food with \(a). \(a) later brought a portion from home to \(b)."
            }
            return "\(a) gave \(b) a portion of food from home."
        case .repay:
            if let first = earlierGift(event) {
                return "On \(Self.date(first.day)), \(b) shared food with \(a). \(a) returned the favour with a portion from home."
            }
            return "\(a) returned a favour by bringing \(b) a portion of food."
        case .picnic: return "\(group) gathered for a spring picnic."
        case .lanterns: return "\(group) met beneath the summer lanterns."
        case .feast: return "\(group) came together for the harvest feast. \(a) shared a portion with \(b)."
        case .fireside: return "\(group) gathered around the winter fire."
        case .traveller: return "\(a) welcomed \(b) from the airship."
        case .rivalry: return "\(a) and \(b) met as rivals."
        }
    }
}
