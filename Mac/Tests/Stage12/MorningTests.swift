import Foundation

@main @MainActor
enum MorningTests {
    static let streets = District(StreetPanel.allCases)
    static let half = NeighbourShift.midpoint

    static func main() throws {
        let args = CommandLine.arguments
        if args.count == 3 { try projection(URL(fileURLWithPath: args[1]), channel: args[2]); return }
        if args.count == 2 { try upgrade(URL(fileURLWithPath: args[1])); return }
        admission()
        try relay()
        try interruptions()
        var counts = MorningTally()
        for seed in [71,11,137,9,3,129] {
            var state = VillageState(seed: UInt64(seed), streets: streets)
            for day in 0..<128 {
                state.setPace(seed == 11 ? .villageLife : .generations)
                let layout = District(rawValue: [0,1,2,3,5,6,7][day % 7])
                _ = try compare(&state, layout, ranked: seed != 71 && day % 3 != 0, counts: &counts)
            }
            counts.resetIDs()
        }
        counts.report()
        precondition(counts.kinds.count == AmbitionKind.allCases.count && counts.actions.count == PostAction.allCases.count)
        precondition(counts.changed > 0 && counts.done > 0 && counts.cancelled > 0 && counts.layouts.count == 7)
    }

    /// Vary frame boundaries across a half-hour, including the last tick of
    /// a flight. An accepted code must have exactly the same effect on both.
    static func compare(_ state: inout VillageState, _ layout: District, ranked: Bool,
                        counts: inout MorningTally) throws -> [Receipt] {
        var other = state
        var receipts = [Receipt]()
        let end = state.elapsed + 48 * half
        while state.elapsed < end {
            if ranked, let request = GoalRequest(state), let choice = GoalFeatures.rank(request.options) {
                var a = VillageAgent(state, streets: layout), b = VillageAgent(other, streets: layout)
                precondition(!a.accept(request, label: choice))
                a.start(0, streets: layout)
                b.start(0, streets: layout)
                precondition(!a.accept(request, label: -1) && !a.accept(request, label: request.options.count))
                precondition(a.accept(request, label: choice) && !a.accept(request, label: choice))
                let code = a.state.post.pending!.signal
                b.project(code + 48 * 4)
                precondition(b.state.post.pending == nil)
                b.project(code)
                b.project(code)
                precondition(a.state == b.state && a.state.valid)
                state = a.state
                other = b.state
                counts.ranked += 1
                if let base = GoalFeatures.rank(request.options, memory: false), base != choice { counts.changed += 1 }
            }
            handover(state)
            let before = state
            let step = min(end - state.elapsed, half - state.elapsed % half)
            let events = state.advance(step, streets: layout)
            var copy = [Receipt]()
            let first = step / 3
            for delta in [first,step-first-1,1] where delta > 0 { copy += other.advance(delta, streets: layout) }
            precondition(state == other && state.valid && copy == events)
            receipts += events
            if state.elapsed % half == 0 { counts.check(before, state) }
        }
        let data = try JSONEncoder().encode(state)
        let copy = try JSONDecoder().decode(VillageState.self, from: data)
        precondition(copy == state && data.count < VillageState.byteLimit)
        counts.peak = max(counts.peak, data.count)
        return receipts
    }
}
