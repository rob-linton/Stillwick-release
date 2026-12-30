import Foundation

/// A root action can include both evening labels. Each scenario uses the
/// same later draws for every action and never touches the village RNG.
struct ForecastChoice: Equatable {
    let label: Int
    let visit: Int?
    let preference: Double
}

extension VillageDecision {
    func alternatives(visit: Int?) -> [ForecastChoice] {
        let scores: [Double]
        var evening: [Double] = []
        switch self {
        case .place(let request): scores = request.options.map { $0.score() }
        case .morning(let request): scores = request.options.map { $0.score() }
        case .neighbours(let request): scores = request.goals.map { $0.score(remembering: true) }
        case .lunch(let request): scores = request.plan.options.map { $0.features.score }
        case .tea(let request):
            scores = request.options.map(TeaRanker.score)
            if visit != nil { evening = request.visits.map { TeaRanker.score($0.input) } }
        }
        guard scores.allSatisfy(\.isFinite), evening.allSatisfy(\.isFinite) else { return [] }
        var choices = [ForecastChoice]()
        for (i, score) in scores.enumerated() {
            if evening.isEmpty { choices.append(.init(label: i, visit: nil, preference: score)) }
            for (j, extra) in evening.enumerated() {
                choices.append(.init(label: i, visit: j, preference: score + extra))
            }
        }
        return choices
    }

    /// These writes are confined to a disposable value. There are no
    /// leases, family archives, journal listeners or live receipts here.
    func project(_ choice: ForecastChoice, into state: inout VillageState) {
        let i = choice.label
        switch self {
        case .place(let r): state.record(PlaceChoice(revision: r.revision, label: i, site: r.sites[i]))
        case .morning(let r): state.record(GoalChoice(revision: r.revision, label: i))
        case .neighbours(let r):
            if let story = r.choice(at: i) { state.record(story) }
        case .lunch(let r):
            if let offer = r.plan.choice(at: i) { state.record(offer) }
        case .tea(let r):
            if let invite = r.invitation(label: i, visit: choice.visit) { state.record(invite) }
        }
    }

    /// Baseline policy first, then a rules-only future if the worker
    /// rests. Further scenarios sample plausible later actions from the
    /// trained scores with Gumbel noise. No recursive search.
    static func forecast(_ state: inout VillageState, scenario: Int) {
        guard scenario != 1, let menu = Self(state) else { return }
        let (label, visit) = menu.decide(teaRank)
        guard let label else { return }
        var choice = ForecastChoice(label: label, visit: visit, preference: 0)
        if scenario >= 2 {
            let revision = UInt64(state.neighbourhood.revision)
            var random = VillageRandom(seed: state.seed ^ (revision &* 31) ^ (UInt64(scenario) &* 0x9e3779b97f4a7c15))
            var best = -Double.infinity
            for option in menu.alternatives(visit: visit) {
                let uniform = (Double(random.choose(1 << 24)) + 0.5) / Double(1 << 24)
                let value = option.preference - 0.65 * log(-log(uniform))
                if value > best { best = value; choice = option }
            }
        }
        menu.project(choice, into: &state)
    }
}
