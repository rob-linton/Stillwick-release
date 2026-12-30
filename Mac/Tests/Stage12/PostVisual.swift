import AppKit

/// Real appointments in a private village. The same layer graph is used
/// for the checks, the contact sheets and the animation reel.
@main @MainActor enum PostVisual {
    static let streets = District(StreetPanel.allCases)
    static let hour = NeighbourShift.duration

    static func main() async throws {
        let args = CommandLine.arguments, bundle = Bundle(path: args[1])!
        let shots = PostShots.examples()
        precondition(Set(shots.values.map { $0.familyScene[0].panel }) == Set(StreetPanel.allCases))
        precondition(AmbitionKind.allCases.allSatisfy { StoryInk.package($0) != nil })
        let reel = args.contains("--reel")
        let letter = args.contains("--letter")
        let directory = args.contains("--preview") ? URL(fileURLWithPath: args[3]) : nil
        for action in PostShots.order(letterOnly: letter) {
            guard let state = shots[action] else { preconditionFailure("No appointment for \(action)") }
            if reel || letter || directory != nil {
                try await shot(state, action, bundle, directory)
            } else {
                try autoreleasepool { try verify(state, bundle) }
                print(action, state.lineage.day, state.familyScene[0].panel, state.familyScene[0].people.map(\.name))
            }
        }
    }

    static func path(_ state: VillageState) -> FamilyMarch {
        let scene = state.familyScene[0]
        let occupied = NeighbourPlan(state).bookings.filter { $0.site.lane.panel == scene.panel }
        return FamilyMarch(scene, day: state.lineage.day, avoiding: Set(occupied.map(\.site)))
    }

    static func shot(_ state: VillageState, _ action: PostAction, _ bundle: Bundle,
                     _ directory: URL?) async throws {
        let route = path(state), mark = route.lane.counter
        let offset: Int
        switch action {
        case .write: offset = 787
        case .reply: offset = 1012
        case .post: offset = 881
        case .sort: offset = 895
        case .play: offset = 788
        case .shop: offset = 797
        case .look: offset = 812
        case .garden: offset = 790
        case .feed: offset = 844
        case .sweep: offset = 822
        case .together: offset = 552
        default: offset = 900
        }
        let range = PostShots.range(action)
        let move = action == .together ? -0.57 : 0.21
        let center = mark.x + route.lane.approach * mark.height * move
        var first = state
        first.advance(directory == nil ? range.lowerBound : offset, streets: streets)
        precondition(first.valid)
        try await ReviewClip.draw(first, streets: streets, name: action.rawValue, panel: route.scene.panel,
            stop: mark, center: center, count: range.count/2, bundle: bundle, directory: directory)
    }
}
