/// Social memories refer to shop roles. The engine clears these on succession,
/// so resolve each role against the living cast, never the original founders.
extension JournalBook {
    func resident(_ person: Person) -> Villager? {
        if person == .smith { return state.lineage.holder(.smith) }
        if person == .apprentice { return state.lineage.holder(.apprentice) }
        guard let trade = Neighbour.allCases.first(where: { Person($0) == person }) else { return nil }
        return state.lineage.holder(trade.role)
    }

    var invitation: Invitation? { state.neighbourhood.society.invitation }

    var sources: [Recollection] {
        guard let invite = invitation else { return [] }
        return state.neighbourhood.society.memories.known(to: .tea)
            .filter { invite.evidence.contains($0.mark) }.reversed()
    }

    var teaOutcome: String? {
        guard let invite = invitation else { return nil }
        let guest = Person(invite.guest)
        let name = resident(guest)?.name ?? "the \(invite.guest.role.journalName)"
        let met = state.neighbourhood.society.memories.known(to: .tea).contains {
            $0.kind == .tea && $0.day == invite.day && $0.other == guest
        }
        return met ? "\(name) joined the tea keeper." : "\(name) was invited to tea."
    }

    func account(_ fact: Recollection) -> String {
        let a = resident(fact.owner)?.name ?? "A neighbour"
        let b = resident(fact.other)?.name ?? "a neighbour"
        switch fact.kind {
        case .met: return "\(a) met \(b)."
        case .helped: return "\(a) helped \(b)."
        case .received: return "\(a) received help from \(b)."
        case .disappointed: return "\(a) remembered a missed exchange with \(b)."
        case .gave: return "\(a) gave \(b) a loaf of bread."
        case .gift: return "\(a) received a loaf of bread from \(b)."
        case .taught: return "\(a) showed \(b) how to bake."
        case .learned: return "\(a) learnt from \(b) at the oven."
        case .tea: return "\(a) shared tea with \(b)."
        case .stroll: return "\(a) and \(b) spent time together on a visit."
        }
    }
}
