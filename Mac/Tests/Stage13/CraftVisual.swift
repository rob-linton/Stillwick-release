import AppKit

@main @MainActor enum CraftVisual {
    static func main() async throws {
        let args = CommandLine.arguments
        let bundle = Bundle(path: args[1])!
        let shots = CraftShots.examples()
        if args.contains("--reel") {
            for key in CraftShots.order {
                guard let state = shots[key] else { preconditionFailure("No example for " + key.name) }
                try await draw(state, key, bundle, nil)
            }
            return
        }
        let directory = args.contains("--preview") ? URL(fileURLWithPath: args[3]) : nil
        let keys = shots.keys.sorted { $0.name < $1.name }
        for key in keys {
            let state = shots[key]!
            if let directory {
                try await draw(state, key, bundle, directory)
            } else {
                try autoreleasepool { try verify(state, bundle) }
            }
            print(key.name, state.elapsed, state.familyScene[0].people.map(\.name))
        }
        precondition(CraftShots.order.allSatisfy { shots[$0] != nil })
        precondition(Set(shots.keys.map(\.kind)) == Set(PlaceKind.allCases))
        precondition(Set(shots.keys.map(\.action)) == Set(PlaceAction.allCases))
    }

    private static func draw(_ state: VillageState, _ shot: CraftShots.Shot, _ bundle: Bundle,
                             _ directory: URL?) async throws {
        let scene = state.familyScene[0]
        let march = FamilyMarch(scene, day: state.lineage.day, avoiding: [])
        let mark = march.lane.counter
        let center = (march.tracks[0].stop.x + mark.x)/2
        let clip = PlaceWorkerPage.clip(scene.place!, 0, count: march.tracks.count)
        let offset: Int
        switch clip {
        case "water", "taste", "feed", "butterfly", "read": offset = 823
        case "measure", "sand", "look": offset = 840
        case "saw": offset = 868
        case "plant", "gear": offset = 887
        default: offset = 900
        }
        var first = state
        first.advance(directory == nil ? CraftShots.range.lowerBound : offset, streets: CraftShots.streets)
        precondition(first.valid, shot.name)
        try await ReviewClip.draw(first, streets: CraftShots.streets, name: shot.name, panel: scene.panel,
            stop: mark, center: center, count: CraftShots.range.count/2, bundle: bundle, directory: directory)
    }
}
