import Foundation

/// All arrays retain the original primary menu indices. Letter permutation
/// belongs to the worker. A distinct evening visit stays on the CPU.
struct ThoughtBrief: Sendable {
    let subject: String
    let context: String
    let options: [String]
    let actors: [Int]
    let partners: [Int?]
    let evidence: [[Int]]
    private let purposes: [MindAim?]
    private let village: UUID
    private let revision: Int

    init?(_ menu: VillageDecision, state: VillageState, previous: [ThoughtRecord]) {
        guard let count = menu.thoughtCount(in: state), (2...9).contains(count) else { return nil }
        var actions = [MindChoice.Opportunity]()
        for label in 0..<count {
            let choice = ForecastChoice(label: label, visit: nil, preference: 0)
            let available = MindChoice.opportunities(menu, choice, in: state)
            guard available.count == 1 else { return nil }
            actions.append(available[0])
        }
        let ids = Set(actions.map(\.actor) + actions.compactMap(\.other))
        let people = ids.compactMap(state.lineage.person)
        guard people.count == ids.count else { return nil }
        var names = [Int: String]()
        for person in people {
            let duplicate = people.contains { $0.name == person.name && $0.id != person.id }
            names[person.id] = duplicate ? "\(person.name) (\(person.id))" : person.name
        }
        options = actions.indices.compactMap { menu.thoughtAction($0, actions[$0], names: names, state: state) }
        guard options.count == count, Set(options).count == count else { return nil }
        actors = actions.map(\.actor)
        partners = actions.map(\.other)
        purposes = actions.map { $0.rivalry ? nil : $0.aim }
        village = state.village
        revision = state.neighbourhood.revision
        let who = Set(actors).count == 1 ? (names[actors[0]] ?? "Village") : "Village"
        let topic: String
        switch menu {
        case .place: topic = "Choosing a destination"
        case .morning: topic = "Morning plans"
        case .neighbours: topic = "Planning a visit"
        case .lunch: topic = "Sharing supplies"
        case .tea: topic = "Choosing a guest"
        }
        subject = who + " · " + topic
        let opening = "Stillwick day \(state.date.day), \(state.date.hour):30. \(menu.thoughtQuestion)"
        guard Set(actors).count == 1 else {
            context = opening + "\nChoose between public proposals. Respect the people involved. Their private needs and feelings are unknown."
            evidence = Array(repeating: [], count: count)
            return
        }
        guard let mind = state.minds.mind(actions[0].actor),
              let facts = ThoughtContext(mind: mind, actions: actions, names: names, state: state, previous: previous)
        else { return nil }
        context = opening + "\n" + facts.lines.joined(separator: "\n")
        evidence = facts.evidence
    }

    func matches(state: VillageState) -> Bool {
        village == state.village && revision == state.neighbourhood.revision
    }

    /// A soft prior for a later, independently available opportunity.
    /// A familiar person strengthens a compatible plan. A confrontation
    /// never counts as pursuing a friendship.
    func continuation(label: Int, previous: [ThoughtRecord], state: VillageState) -> Double {
        guard village == state.village, revision == state.neighbourhood.revision,
              actors.indices.contains(label), let purpose = purposes[label],
              let plan = ThoughtRecord.latest(for: actors[label], previous: previous, in: state),
              plan.aim == purpose else { return 0 }
        let same = plan.partner != nil && plan.partner == partners[label]
        let weight = same ? 0.6 : plan.partner == nil ? 0.4 : 0.25
        let age = Double(revision * NeighbourShift.midpoint - plan.tick) / Double(ThoughtRecord.day)
        return weight / (1 + age / 4)
    }
}
