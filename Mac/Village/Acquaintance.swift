/// A relationship is directional. Two accounts of a delivery can have
/// different effects. Infer the current mood from bounded personal history.
struct Acquaintance: Equatable {
    let affection, trust, familiarity, gratitude, rivalry: Int
    let mentor, interest: Bool

    init(_ owner: Person, toward other: Person, memories: Recollections, affection: Int) {
        let traits = owner.character
        let facts = memories.known(to: owner).filter { $0.other == other }
        func saw(_ kind: Recollection.Kind) -> Bool { facts.contains { $0.kind == kind } }
        self.affection = affection
        familiarity = min(10, affection + facts.count)
        gratitude = min(10, (saw(.received) ? 4 : 0) + (saw(.gift) ? 6 : 0) + (saw(.learned) ? 4 : 0))
        mentor = saw(.learned)
        rivalry = saw(.disappointed) ? max(1, (traits.ambition + 10 - traits.patience) / 2) : 0
        trust = min(10, max(0, familiarity / 2 + gratitude / 2 + traits.loyalty / 4 - rivalry))
        // Only unrelated adult shopkeepers can develop a tentative interest.
        let adults: Set<Person> = [.baker,.fruit,.post,.fisher,.merchant,.tea]
        interest = adults.contains(owner) && adults.contains(other) && owner != other &&
            saw(.tea) && trust >= 5 && affection >= 4 && rivalry == 0
    }
}
