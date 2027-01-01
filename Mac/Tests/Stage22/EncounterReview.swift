import AppKit

/// A disposable Generations village. Stills and films replay the exact
/// appointments found in this run, including the original policy and pair.
@main @MainActor enum EncounterReview {
    static let streets = District(StreetPanel.allCases)
    typealias Kind = AssemblyEncounter.Kind

    static func examples() -> [Kind: VillageState] {
        var summary = [Kind: Int](), seen = Set<Visit>()
        var best = [Kind: VillageState]()
        let preferred: [Kind: Visit] = [.debate: .market, .amendment: .west, .evidence: .east, .lesson: .east]
        func score(_ state: VillageState) -> Int {
            let call = state.council.assembly!, detail = call.encounter!
            let ages = state.familyScene[0].people.map { $0.age(on: state.lineage.day) }
            let generations = detail.kind == .lesson && ages[0] - ages[1] >= 25
            let decided = detail.choice == .acceptTerms || detail.choice == .refuseTerms
            return (preferred[detail.kind] == call.street ? 6 : 0) + (generations || decided ? 5 : 0)
                + (call.policy != nil ? 1 : 0) + (call.cast.count == 4 ? 1 : 0)
                + (detail.choice == .acceptTerms ? 2 : 0)
        }

        var state = VillageState(seed: 71, streets: streets)
        state.useStage22Policy()
        state.setPace(.generations)
        for _ in 0..<(24*60) {
            state.advance(NeighbourShift.duration, streets: streets)
            guard let call = state.council.assembly, let kind = call.encounter?.kind else { continue }
            EncounterChecks.provenance(state)
            seen.insert(call.street)
            summary[kind, default: 0] += 1
            if let old = best[kind], score(old) >= score(state) { continue }
            best[kind] = state
        }
        for kind in Kind.allCases { print(kind.rawValue, summary[kind, default: 0]) }
        precondition(seen.count == Visit.allCases.count && best.count == Kind.allCases.count, "\(summary)")
        return best
    }

    static func main() async throws {
        let args = CommandLine.arguments, bundle = Bundle(path: args[1])!
        let out = URL(fileURLWithPath: args[2]), cache = URL(fileURLWithPath: args[3])
        let recording = args.count == 5
        if !recording {
            AssemblyChecks.coverage()
            EncounterChecks.directed()
        }
        let samples = recording ? [:] : examples()
        for kind in Kind.allCases {
            if recording && args[4] != kind.rawValue { continue }
            let file = cache.appendingPathComponent(kind.rawValue + ".json")
            if let state = samples[kind] { try JSONEncoder().encode(state).write(to: file) }
            let state = try JSONDecoder().decode(VillageState.self, from: Data(contentsOf: file))
            let scene = state.familyScene[0], call = scene.assembly!, detail = call.encounter!
            precondition(state.valid && detail.kind == kind)
            let sites = Set(NeighbourPlan(state).bookings.map(\.site))
            let march = FamilyMarch(scene, day: state.lineage.day, avoiding: sites)
            let point = march.lane.counter
            if !recording {
                try EncounterChecks.motion(state, streets: streets, bundle: bundle)
                print(kind.rawValue, scene.panel.rawValue, state.elapsed, scene.people.map(\.name),
                      scene.people.map { $0.age(on: state.lineage.day) },
                      call.policy?.title ?? "-", detail.condition?.title ?? "-", detail.choice?.rawValue ?? "-")
            }
            for offset in recording ? [420] : [849,900,957] {
                var snapshot = state
                snapshot.advance(offset, streets: streets)
                try await ReviewClip.draw(snapshot, streets: streets, name: kind.rawValue + String(offset),
                                          panel: scene.panel, stop: point, center: point.x, count: 480,
                                          bundle: bundle, directory: recording ? nil : out)
            }
        }
    }
}
