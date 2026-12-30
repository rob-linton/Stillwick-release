import Foundation

/// The owner and the saver independently reconstruct this same menu from
/// the last settlement. A delayed pulse cannot reuse a slot in a later hour.
struct StoryChoice: Equatable, Codable {
    let revision, label: Int
    let proposal: StoryProposal
    private static let base = 2_000_000_000
    var signal: Int { Self.base + revision * 10 + label }

    static func read(_ code: Int) -> (revision: Int, label: Int)? {
        guard (base...13_111_111_118).contains(code) else { return nil }
        let revision = (code - base) / 10, label = code % 10
        guard label < 9, !revision.isMultiple(of: 2),
              StoryPlan.hours.contains(VillageDate(ticks: (revision + 1) * NeighbourShift.midpoint).hour)
        else { return nil }
        return (revision, label)
    }
}

struct StoryRequest: Equatable {
    let village: UUID
    let revision: Int
    let plan: StoryPlan
    let goals: [PersonalGoals]

    init?(_ state: VillageState) {
        let date = state.date
        guard state.stories.pending == nil, (30..<58).contains(date.minute),
              StoryPlan.hours.contains(date.hour + 1) else { return nil }
        village = state.village
        revision = state.neighbourhood.revision
        plan = Self.forecast(state)
        guard (2...9).contains(plan.options.count) else { return nil }
        goals = plan.options.map { PersonalGoals($0, state: state) }
    }

    static func forecast(_ state: VillageState) -> StoryPlan {
        var life = state.life, town = state.neighbourhood
        let tick = (town.revision + 1) * NeighbourShift.midpoint
        let date = VillageDate(ticks: tick)
        town.advance(through: tick, seed: state.seed, streets: town.district,
                     leave: life.leave(at: date.hour), familyDay: life.lineage.day)
        life.plan(town, at: date)
        return StoryPlan(life: life, town: town, homes: state.homes, recent: state.stories.history, tick: tick)
    }

    func choice(at label: Int) -> StoryChoice? {
        guard plan.options.indices.contains(label) else { return nil }
        return StoryChoice(revision: revision, label: label, proposal: plan.options[label])
    }
}
