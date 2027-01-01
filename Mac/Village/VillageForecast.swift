import Foundation

/// One frozen comparison shared by all paths. A round is a matched set
/// of paths, one per legal choice, with a common policy and horizon.
struct VillageForecast {
    struct Result: Equatable {
        let label: Int
        let visit: Int?
        let futures: Int
        var language: LanguageDecision? = nil
    }

    let menu: VillageDecision
    let initial: VillageState
    let streets: District
    let original: Result
    let choices: [ForecastChoice]
    let personalScores: [Double]
    let base: Int
    let rounds: Int
    let supper: Int

    init?(_ menu: VillageDecision, in initial: VillageState, streets: District, original: Result, limit: Int, personal: Bool = true) {
        let choices = menu.alternatives(visit: original.visit)
        guard choices.count > 1, !streets.visible.isEmpty, initial.elapsed < 999_999_000_000,
              let base = choices.firstIndex(where: { $0.label == original.label && $0.visit == original.visit })
        else { return nil }
        self.menu = menu
        self.initial = initial
        self.streets = streets
        self.original = original
        self.choices = choices
        // Score private evidence once from the real resident's snapshot.
        personalScores = choices.map { personal ? MindChoice.adjustment(menu, $0, in: initial) : 0 }
        self.base = base
        rounds = min(Self.maximum, max(0, limit)) / choices.count
        supper = initial.neighbourhood.revision + (19 - initial.date.hour) * 2
    }

    /// A timeout cannot favour the first action in the menu.
    func round(_ scenario: Int, allowed: () -> Bool) -> [Double]? {
        var pass = [Double]()
        for choice in choices {
            guard !Task.isCancelled, allowed(),
                  let score = assess(choice, scenario: scenario, allowed: allowed) else { return nil }
            pass.append(score)
        }
        return pass
    }

    func resolve(_ passes: [[Double]], adjustments: [Double] = []) -> Result? {
        guard !Task.isCancelled else { return nil }
        guard !passes.isEmpty else { return original }
        var totals = [Double](repeating: 0, count: choices.count)
        for pass in passes {
            for i in pass.indices { totals[i] += pass[i] }
        }
        func value(_ i: Int) -> Double {
            choices[i].preference + personalScores[i] + totals[i] / Double(passes.count)
                + (adjustments.count == choices.count ? adjustments[i] : 0)
        }
        var winner = base
        for i in choices.indices where value(i) > value(winner) { winner = i }
        if choices.indices.contains(where: { $0 != winner && value($0) == value(winner) }) { winner = base }
        return Result(label: choices[winner].label, visit: choices[winner].visit,
                      futures: passes.count * choices.count)
    }

    private func assess(_ choice: ForecastChoice, scenario: Int, allowed: () -> Bool) -> Double? {
        var world = initial
        menu.project(choice, into: &world)
        let days: Int
        switch menu {
        case .morning, .place: days = 7
        default: days = 4
        }
        let finish = supper + days * 48
        var first = 0.0
        while world.neighbourhood.revision < finish {
            guard !Task.isCancelled, allowed() else { return nil }
            let boundary = (world.neighbourhood.revision + 1) * NeighbourShift.midpoint
            world.advance(boundary - world.elapsed, streets: streets, projecting: true)
            if world.neighbourhood.revision == supper {
                first = ForecastOutcome.social(world, since: initial)
            }
            if world.neighbourhood.revision < finish && !world.neighbourhood.revision.isMultiple(of: 2) {
                VillageDecision.forecast(&world, scenario: scenario)
            }
        }
        return ForecastOutcome.value(menu, choice, world: world, initial: initial, first: first)
    }
}
