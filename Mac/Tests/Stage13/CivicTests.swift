import Foundation

@main @MainActor enum CivicTests {
    static let streets = District(StreetPanel.allCases)
    static let half = NeighbourShift.midpoint

    static func main() throws {
        let args = CommandLine.arguments
        if args.count == 3 { try projection(URL(fileURLWithPath: args[1]), channel: args[2]); return }
        if args.count == 2 { try upgrade(URL(fileURLWithPath: args[1])); return }
        try relay()
        try funding()
        for lanes in [District([.market]), District([.market,.east]), streets] {
            try replay(lanes)
        }
    }

    private static func replay(_ lanes: District) throws {
        var state = VillageState(seed: 71, streets: lanes)
        state.setPace(.generations)
        var shadow = state, actions = Set<PlaceAction>(), comments = Set<BulletinKind>()
        var changes = 0, pairs = 0, votes = 0, shared = 0, letters = 0, peak = 0
        for step in 1...(48 * 250) {
            if let request = PlaceRequest(state), let index = PlaceFeatures.rank(request.options) {
                var a = VillageAgent(state, streets: lanes), b = VillageAgent(shadow, streets: lanes)
                precondition(!a.accept(request, label: index))
                a.start(0, streets: lanes)
                b.start(0, streets: lanes)
                precondition(!a.accept(request, label: -1) && !a.accept(request, label: request.options.count))
                precondition(a.accept(request, label: index) && !a.accept(request, label: index))
                let signal = a.state.places.pending!.signal
                b.project(signal + 48*8)
                precondition(b.state.places.pending == nil)
                b.project(signal)
                b.project(signal)
                precondition(a.state == b.state && a.state.valid)
                state = a.state
                shadow = b.state
                votes += 1
                if let base = PlaceFeatures.rank(request.options, remembering: false) {
                    pairs += 1
                    if base != index { changes += 1 }
                }
            }
            let before = state
            let whole = state.advance(half, streets: lanes)
            let split = shadow.advance(half-1, streets: lanes) + shadow.advance(1, streets: lanes)
            precondition(state == shadow && whole == split && state.valid)
            if let row = state.bulletins.last, row.tick == state.elapsed { comments.insert(row.kind) }
            if let work = state.places.call {
                guard let cast = state.life.appointment?.cast else { fatalError("Unstaffed work") }
                precondition(lanes.visible.contains(work.street) && state.familyScene.first?.place == work)
                precondition(state.stories.current == nil && state.post.call == nil)
                precondition(!cast.contains(state.neighbourhood.production?.worker ?? -1))
                actions.insert(work.action)
                if step.isMultiple(of: 2) {
                    if work.kind == .bench && cast.count == 2 { shared += 1 }
                } else {
                    var duplicate = state.places
                    duplicate.settle(state.elapsed, life: state.life, post: state.post)
                    precondition(duplicate == state.places)
                    let a = before.places.sites[work.site], b = state.places.sites[work.site]
                    switch work.action {
                    case .prepare,.build,.finish: precondition(b.progress == a.progress + 1 && b.supplies == a.supplies - 1)
                    case .visit,.celebrate: precondition(b.visits == a.visits + 1 && a.built)
                    case .repair,.tend: precondition(b.wear == 0 && a.wear >= 2 && b.repairs == a.repairs + 1)
                    }
                }
            }
            for site in state.places.sites where site.letter != nil {
                if before.places.sites[site.id].letter != site.letter {
                    precondition(state.post.log.last?.step == .finished && state.post.log.last?.letter == site.letter)
                    letters += 1
                }
            }
            if step % 48 == 1 {
                let saved = try JSONEncoder().encode(state)
                shadow = try JSONDecoder().decode(VillageState.self, from: saved)
                peak = max(peak, saved.count)
            }
        }
        let sites = state.places.sites
        precondition(sites.count == 8 && sites.allSatisfy { $0.built && $0.repairs > 0 && $0.visits > 0 })
        precondition(Set(sites.map(\.street)) == Set(lanes.visible) && sites.contains { $0.transfers > 0 })
        precondition(actions.count == PlaceAction.allCases.count && comments.count == BulletinKind.allCases.count)
        precondition(letters > 0 && shared > 0 && changes > 0 && peak < VillageState.byteLimit)
        print(lanes.visible.count, "streets, 8 landmarks, bench pairs", shared, "parcels", letters,
              "ranked", votes, "paired", pairs, "changes", changes, "peak", peak)
    }
}
