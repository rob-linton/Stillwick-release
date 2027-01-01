/// A short, immutable description of each feasible visit. This ranker uses
/// only eight bounded features. The optional LLM has its own ThoughtBrief.
struct PersonalGoals: Equatable, Sendable {
    let bond, inclination, absence, need, grief, kin, gratitude, recent: Double

    init(_ option: StoryProposal, state: VillageState) {
        let a = option.cast[0], b = option.cast[1], lineage = state.lineage
        let actor = lineage.person(a)!, guest = lineage.person(b)!
        let tie = lineage.bond(a, b)
        bond = Double(lineage.affinity(a, toward: b)) / 100
        let helping = option.kind.transfers || option.kind == .comfort
        let trait = helping ? actor.generosity : option.kind == .wave ? actor.curiosity : actor.sociability
        inclination = Double(trait) / 10
        absence = Double(min(90, max(0, lineage.day - (tie?.last ?? -90)))) / 90
        need = option.kind.transfers && (state.homes.account(for: b)?.need ?? 0) > 0 ? 1 : 0
        grief = option.kind == .comfort ? 1 : 0
        kin = actor.partner == b || guest.guardian == a || actor.related(to: guest) ? 1 : 0
        gratitude = option.kind == .repay ? 1 : option.cause == nil ? 0 : 0.65
        recent = state.stories.history.suffix(4).contains {
            $0.cast.contains(a) && $0.cast.contains(b) || $0.kind == option.kind
        } ? 1 : 0
    }

    func score(remembering: Bool) -> Double {
        let values = [bond, inclination, absence, need, grief, kin, remembering ? gratitude : 0, recent]
        guard values.allSatisfy({ (0...1).contains($0) }) else { return .nan }
        return zip(values, StoryWeights.coefficients).reduce(0) { $0 + $1.0 * $1.1 }
    }

    static func rank(_ list: [Self], remembering: Bool = true) -> Int? {
        guard (2...9).contains(list.count), !Task.isCancelled else { return nil }
        let scores = list.map { $0.score(remembering: remembering) }
        guard scores.allSatisfy(\.isFinite), let top = scores.max(),
              scores.filter({ $0 == top }).count == 1 else { return nil }
        return scores.firstIndex(of: top)
    }
}
