/// One linear comparison across at most four choices per watched day.
struct GoalFeatures: Equatable, Sendable {
    let inputs: [Double]

    init(_ option: GoalOption, _ state: VillageState) {
        let a = option.owner, b = option.partner, kind = option.kind
        let owner = state.lineage.person(a)!, peer = state.lineage.person(b)!
        let home = state.homes.account(for: a)!
        let history = state.post.goals.last { $0.owner == a && $0.kind == kind }
        let gift = state.stories.history.contains { $0.kind.transfers && $0.cast[0] == b && $0.cast[1] == a }
        let interest = kind == .care ? owner.generosity : kind == .reunion ? owner.sociability : owner.curiosity
        var need = 0.0
        switch kind {
        case .care:
            if peer.grievingUntil > state.lineage.day || (state.homes.account(for: b)?.need ?? 0) > 0 { need = 1 }
        case .tackle: need = state.neighbourhood.market.tackle == 0 ? 1 : 0.25
        case .learn, .teach: need = 0.5
        case .concert: need = state.lineage.day % 90 < 7 ? 1 : 0
        default: break
        }
        inputs = [Double(interest)/10, Double(state.lineage.affinity(a, toward: b))/100,
                  need, gift && kind == .care ? 1 : 0, home.coins < kind.price + home.need && kind.price > 0 ? 1 : 0,
                  history?.status == .abandoned ? 1 : 0, history?.status == .fulfilled ? 1 : 0,
                  kind == .reunion || kind == .care ? 0 : 1]
    }

    func score(memory: Bool = true) -> Double {
        GoalWeights.coefficients.indices.reduce(0.0) { value, i in
            value + (!memory && [3,5,6].contains(i) ? 0 : inputs[i] * GoalWeights.coefficients[i])
        }
    }

    static func rank(_ options: [Self], memory: Bool = true) -> Int? {
        guard (2...4).contains(options.count), !Task.isCancelled else { return nil }
        let scores = options.map { $0.score(memory: memory) }
        guard let best = scores.max(), best.isFinite, scores.filter({ $0 == best }).count == 1 else { return nil }
        return scores.firstIndex(of: best)
    }
}
