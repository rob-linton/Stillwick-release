import AppKit

/// Review performances from a fresh village. No office, vote, site or
/// extra appointment is inserted for the camera.
@main @MainActor enum AssemblyReview {
    static let streets = District(StreetPanel.allCases)
    typealias Kind = AssemblyCall.Occasion

    static func examples(_ recording: Bool) -> [Kind: VillageState] {
        var state = VillageState(seed: 71, streets: streets)
        state.useStage21Policy()
        state.setPace(.generations)
        var visited = Set<Visit>(), counts = [Kind: Int]()
        var result = [Kind: VillageState]()
        let preferred: [Kind: Visit] = [.council: .market, .notice: .west, .petition: .east, .handover: .market]
        let hour = NeighbourShift.duration
        func score(_ call: AssemblyCall) -> Int {
            (call.street == preferred[call.occasion] ? 3 : 0) + (call.policy == nil ? 0 : 1)
        }
        for _ in 0..<(24 * 24) {
            state.advance(hour, streets: streets)
            guard let call = state.council.assembly else { continue }
            precondition(state.valid && call.start == state.elapsed && state.life.appointment?.cast == call.cast)
            precondition(state.post.call == nil && state.stories.current == nil && state.places.call == nil)
            precondition(state.collective.call == nil && state.lineage.day >= 0)
            let others = NeighbourPlan(state).bookings.compactMap { state.lineage.holder($0.person.role)?.id }
            precondition(Set(call.cast).isDisjoint(with: others))
            if let production = state.neighbourhood.production { precondition(!call.cast.contains(production.worker)) }
            visited.insert(call.street)
            counts[call.occasion, default: 0] += 1
            if let old = result[call.occasion]?.council.assembly, score(old) >= score(call) { continue }
            result[call.occasion] = state
        }
        precondition(visited.count == Visit.allCases.count && result.count == Kind.allCases.count)
        if !recording {
            for kind in Kind.allCases { print(kind.rawValue, counts[kind]!) }
        }
        return result
    }

    static func main() async throws {
        let args = CommandLine.arguments
        let bundle = Bundle(path: args[1])!
        let out = URL(fileURLWithPath: args[2])
        let recording = args.count == 4
        if !recording { AssemblyChecks.coverage() }
        let samples = examples(recording)
        for kind in Kind.allCases {
            if recording && args[3] != kind.rawValue { continue }
            let state = samples[kind]!, scene = state.familyScene[0]
            let sites = Set(NeighbourPlan(state).bookings.map(\.site))
            let march = FamilyMarch(scene, day: state.lineage.day, avoiding: sites)
            let point = march.lane.counter
            if !recording {
                try AssemblyChecks.handoff(state, streets: streets, bundle: bundle)
                print(kind.rawValue, scene.panel.rawValue, state.elapsed, scene.people.map(\.name),
                      scene.assembly?.policy?.title ?? "Election")
            }
            let ticks = recording ? [420] : [720, 900, 1010]
            for offset in ticks {
                var snapshot = state
                snapshot.advance(offset, streets: streets)
                try await ReviewClip.draw(snapshot, streets: streets, name: kind.rawValue + String(offset),
                                          panel: scene.panel, stop: point, center: point.x, count: 480,
                                          bundle: bundle, directory: recording ? nil : out)
            }
        }
    }
}
