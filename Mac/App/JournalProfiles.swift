/// For archived residents only the original disposition and dated
/// records are reliable. Living residents can change through experience.
extension Villager {
    var disposition: String { disposition(today: nil) }

    func disposition(today: MindTraits?) -> String {
        func trait(_ level: Int, _ low: String, _ middle: String, _ high: String) -> String {
            level < 50 ? low : (level < 80 ? middle : high)
        }
        let company = trait(today?.sociability ?? sociability * 10, "Reserved", "Companionable", "Outgoing")
        let kindness = trait(today?.generosity ?? generosity * 10, "careful with supplies", "willing to share", "generous")
        let novelty = trait(today?.curiosity ?? curiosity * 10, "fond of routine", "open to new things", "inquisitive")
        return "\(company), \(kindness) and \(novelty)."
    }
}

extension JournalBook {
    func disposition(of person: Villager) -> String {
        person.disposition(today: state.minds.mind(person.id).map(state.social.adapted))
    }

    /// The first ten positions change hands. Only their current occupants
    /// can have memories in the live market ledger.
    func memories(of id: Int) -> [Recollection] {
        guard let role = Person.allCases.first(where: { resident($0)?.id == id }) else { return [] }
        return state.neighbourhood.society.memories.known(to: role).reversed()
    }

    func visits(of id: Int) -> [StoryEvent] {
        state.stories.history.reversed().filter { $0.cast.contains(id) }
    }

    /// Rank from this person's point of view. A warm feeling need not
    /// be reciprocal and two dates of contact need not mean friendship.
    func closest(to id: Int) -> [(id: Int, dates: Int)] {
        let family = state.lineage
        let ties = encounters(of: id).filter { $0.dates > 0 && family.affinity(id, toward: $0.id) > 0 }
        return ties.sorted {
            let lhs = family.affinity(id, toward: $0.id), rhs = family.affinity(id, toward: $1.id)
            if lhs != rhs { return lhs > rhs }
            if $0.dates != $1.dates { return $0.dates > $1.dates }
            return $0.id < $1.id
        }
    }
}
