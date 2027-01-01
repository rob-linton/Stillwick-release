import Foundation

@main @MainActor
enum SocialTests {
    static let streets = District(StreetPanel.allCases)
    static let half = NeighbourShift.midpoint

    static func main() async throws {
        let args = CommandLine.arguments
        if args.count == 3 { try projection(URL(fileURLWithPath: args[1]), channel: args[2]); return }
        if args.count == 2 { try rehearse(URL(fileURLWithPath: args[1])); return }
        try comparison()
        try interruptions()
        try relay()
        try await pause()
    }

    static func living(_ state: VillageState) -> VillageAgent {
        let streets = state.neighbourhood.district
        var agent = VillageAgent(state, streets: streets)
        agent.start(0, streets: streets)
        return agent
    }

    static func first() -> VillageState {
        var state = VillageState(seed: 71, streets: streets)
        state.advance(7 * half, streets: streets)
        return state
    }

    /// Pair each real menu with the same menu after masking the prior gift
    /// feature. Neither ranking is fed into the other's local decision.
    static func comparison() throws {
        var seen = [String: Int](), panels = Set<Visit>()
        var choices = 0, changes = 0, onward = 0, returned = 0, peak = 0
        for seed in 1...6 {
            let layout = District(rawValue: [0,1,2,3,5,6][seed-1])
            var state = VillageState(seed: UInt64(seed), streets: layout)
            if seed > 1 { state.setPace(.generations) }
            for _ in 0..<(48 * 160) {
                if let request = StoryRequest(state), let label = PersonalGoals.rank(request.goals) {
                    var owner = living(state), saver = living(state)
                    precondition(owner.accept(request, label: label))
                    precondition(!owner.accept(request, label: label))
                    let pending = owner.state.stories.pending!
                    saver.project(pending.signal + 10)
                    precondition(saver.state == state)
                    saver.project(pending.signal)
                    saver.project(pending.signal)
                    precondition(saver.state == owner.state && saver.state.valid)
                    let without = PersonalGoals.rank(request.goals, remembering: false)
                    if let without, without != label { changes += 1 }
                    choices += 1
                    state = owner.state
                }
                let before = state
                state.advance(half, streets: layout)
                guard state.valid else { fatalError("Invalid \(state.date), seed \(seed)") }
                if let pending = before.stories.pending {
                    precondition(state.stories.current?.learned == true && state.stories.current?.cast == pending.proposal.cast)
                }
                if state.date.hour == 5 && state.date.minute == 0 {
                    let data = try JSONEncoder().encode(state)
                    let copy = try JSONDecoder().decode(VillageState.self, from: data)
                    precondition(copy == state && data.count < VillageState.byteLimit)
                    peak = max(peak, data.count)
                }
                guard let visit = state.stories.current, visit.tick == state.elapsed else { continue }
                precondition(state.stories.history.last == visit && layout.visible.contains(visit.street))
                seen[visit.kind.rawValue, default: 0] += 1
                panels.insert(visit.street)
                let a = visit.cast[0], b = visit.cast[1]
                if visit.kind.transfers {
                    precondition(before.homes.account(for: a)!.portions == state.homes.account(for: a)!.portions + 1)
                    precondition(before.homes.account(for: b)!.portions == state.homes.account(for: b)!.portions - 1)
                }
                if let id = visit.cause {
                    let prior = before.stories.history.first { $0.id == id }!
                    precondition(prior.cast[1] == a && prior.tick < visit.tick)
                    if prior.cast[0] == b { returned += 1 } else { onward += 1 }
                }
            }
        }
        print("Visits", seen, "ranked", choices, "changed", changes, "returned", returned, "passed on", onward, "peak", peak)
        precondition(panels.count == 3 && changes > 0 && onward > 0 && returned > 0)
        // It can be decades before the first vacancy for a newcomer.
        var town = VillageState(seed: 71, streets: streets)
        town.setPace(.generations)
        while town.lineage.day < 72000 && seen["traveller"] == nil {
            town.advance(48 * half, streets: streets)
            if let arrival = town.stories.history.last(where: { $0.kind == .traveller }) {
                precondition(town.life.recent.contains { $0.kind == .arrival && $0.subject == arrival.cast[1] })
                print("Welcomed a real arrival on", arrival.day)
                seen["traveller"] = 1
            }
        }
        precondition(StoryKind.allCases.allSatisfy { seen[$0.rawValue] != nil })
    }
}
