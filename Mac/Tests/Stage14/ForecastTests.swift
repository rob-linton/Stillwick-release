import Foundation

@main
enum ForecastTests {
    static func main() async throws {
        var changed = 0
        for (seed, panels) in [(71, [StreetPanel.market, .east]), (50, [.market]), (8, StreetPanel.allCases)] {
            let streets = District(panels)
            var state = VillageState(seed: UInt64(seed), streets: streets)
            state.setPace(.generations)
            var hours = Set<Int>()
            for _ in 0..<(48 * 30) {
                state.advance(NeighbourShift.midpoint, streets: streets)
                let hour = state.date.hour
                guard !hours.contains(hour), let menu = VillageDecision(state) else { continue }
                let (label, visit) = menu.decide(VillageDecision.teaRank)
                guard let label, hour != 18 || visit != nil else { continue }
                let original = try JSONDecoder().decode(VillageState.self, from: JSONEncoder().encode(state))
                let winner = await compare(menu, state, streets, label, visit)
                precondition(state == original && state.valid)
                if winner.label != label || winner.visit != visit { changed += 1 }
                state = accept(menu, state, streets, winner)
                hours.insert(hour)
                if hours.count == 7 { break }
            }
            precondition(hours == [5, 6, 9, 11, 14, 17, 18])
            print("Forecast windows", hours.sorted(), "on", panels.count, "display(s)")
        }
        precondition(changed > 0)
        print("Decisions changed from the single ranking", changed)
    }

    private static func compare(_ menu: VillageDecision, _ state: VillageState, _ streets: District,
                                _ label: Int, _ visit: Int?) async -> VillageForecast.Result {
        let choices = menu.alternatives(visit: visit)
        let width = choices.count
        let count: Int, visits: [Int?]
        switch menu {
        case .place(let r): count = r.sites.count; visits = [nil]
        case .morning(let r): count = r.offers.count; visits = [nil]
        case .neighbours(let r): count = r.plan.options.count; visits = [nil]
        case .lunch(let r): count = r.plan.options.count; visits = [nil]
        case .tea(let r): count = r.options.count; visits = r.visits.indices.map { $0 }
        }
        precondition(width > 1 && width == count * visits.count)
        for i in 0..<count {
            precondition(choices.filter { $0.label == i }.map(\.visit) == visits)
        }
        let original = VillageForecast.Result(label: label, visit: visit, futures: 0)
        func run(_ limit: Int, _ allowed: () -> Bool) -> VillageForecast.Result {
            let plan = VillageForecast(menu, in: state, streets: streets, original: original, limit: limit)!
            var results = [[Double]]()
            for i in 0..<plan.rounds {
                guard let pass = plan.round(i, allowed: allowed) else { break }
                results.append(pass)
            }
            return plan.resolve(results)!
        }
        var checks = 0
        let first = run(width) { checks += 1; return true }
        precondition(first.futures == width && checks > width)
        // Cut off the last alternative of each round. Only a complete
        // comparison can replace the original or a previous winner.
        var remaining = checks - 1
        let interrupted = run(width) { remaining -= 1; return remaining >= 0 }
        precondition(interrupted == original)
        remaining = 2 * checks - 1
        let partial = run(2 * width) { remaining -= 1; return remaining >= 0 }
        precondition(partial == first)
        let rounds = state.date.hour == 9 ? 3 : 2
        let full = run(rounds * width) { true }
        precondition(full.futures == rounds * width && full == run(rounds * width + 1, { true }))
        precondition(choices.contains { $0.label == full.label && $0.visit == full.visit })
        let parallel = await VillageForecast.search(menu, in: state, streets: streets, original: original,
                                                     deadline: .infinity, limit: width * 6)
        precondition(parallel == run(width * 6, { true }))
        let expired = await VillageForecast.search(menu, in: state, streets: streets, original: original, deadline: 0)
        precondition(expired == original)
        return full
    }

    private static func accept(_ menu: VillageDecision, _ state: VillageState, _ streets: District,
                               _ winner: VillageForecast.Result) -> VillageState {
        var owner = VillageAgent(state, streets: streets), saver = owner
        owner.start(0, streets: streets)
        saver.start(0, streets: streets)
        precondition(menu.apply(to: &owner, label: winner.label, visit: winner.visit))
        let token: Int
        switch menu {
        case .place: token = owner.state.places.pending!.signal
        case .morning: token = owner.state.post.pending!.signal
        case .neighbours: token = owner.state.stories.pending!.signal
        case .lunch: token = owner.state.neighbourhood.society.help!.signal!
        case .tea: token = owner.state.neighbourhood.society.invitation!.signal!
        }
        saver.project(token)
        saver.project(token)
        precondition(owner.state == saver.state && owner.state.valid)
        var live = owner.state, shown = saver.state
        live.advance(NeighbourShift.duration, streets: streets)
        shown.advance(NeighbourShift.midpoint, streets: streets)
        shown.advance(NeighbourShift.midpoint, streets: streets)
        precondition(live == shown && live.valid)
        return owner.state
    }
}
