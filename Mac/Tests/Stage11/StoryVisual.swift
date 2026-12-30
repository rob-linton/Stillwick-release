import AppKit

/// Each sample starts at a real appointment in a disposable village. The
/// same native stage renders the review and drives the pause tests.
@main @MainActor enum StoryVisual {
    static let streets = District(StreetPanel.allCases)
    static let hour = NeighbourShift.duration

    static func main() async throws {
        let args = CommandLine.arguments, bundle = Bundle(path: args[1])!
        let (shots, onward) = examples()
        precondition(shots.count == StoryKind.allCases.count, "Missing \(StoryKind.allCases.filter { shots[$0] == nil })")
        let chain = args.contains("--chain")
        if args.contains("--preview") || args.contains("--reel") || chain {
            let out = args.contains("--preview") ? URL(fileURLWithPath: args[3]) : nil
            for kind in StoryKind.allCases where !chain || kind == .share || kind == .repay {
                try await shot(shots[kind]!, kind, bundle, directory: out)
                if kind == .repay {
                    try await shot(onward, .share, bundle, directory: out, name: "onward")
                }
            }
        } else {
            try verify(onward, bundle)
            precondition(Set(shots.values.map { $0.familyScene[0].panel }) == Set(StreetPanel.allCases))
            for kind in StoryKind.allCases {
                let state = shots[kind]!
                try autoreleasepool { try verify(state, bundle) }
                print(kind, state.lineage.day, state.familyScene[0].panel, state.familyScene[0].people.map(\.name))
            }
            print("Checked \(shots.count) social appointments, wrist contact, pause, release and all three streets.")
        }
    }

    /// Find a real chain of gifts. Later scenes carry the prior event ID.
    /// Do not infer gratitude merely because the same two people meet.
    static func examples() -> ([StoryKind: VillageState], VillageState) {
        var result = [StoryKind: VillageState]()
        var recent = [Int: VillageState](), onward: VillageState?
        var state = VillageState(seed: 71, streets: streets)
        state.setPace(.generations)
        for _ in 0..<(24*1800) {
            if let visit = state.stories.current {
                if result[visit.kind] == nil { result[visit.kind] = state }
                if onward == nil && visit.kind.transfers {
                    recent = recent.filter { $0.key >= visit.id - 2 * VillageStories.capacity }
                    recent[visit.id] = state
                    if visit.kind == .share, let second = visit.cause.flatMap({ recent[$0] }),
                       let repayment = second.stories.current, repayment.kind == .repay,
                       let first = repayment.cause.flatMap({ recent[$0] }),
                       let gift = first.stories.current, gift.kind == .share,
                       Set([gift.street, repayment.street, visit.street]).count == 3 {
                        result[.share] = first
                        result[.repay] = second
                        onward = state
                    }
                }
                if result.count == StoryKind.allCases.count && onward != nil { break }
            }
            state.advance(hour, streets: streets)
        }
        guard let onward else { preconditionFailure("No linked return and onward gift") }
        return (result, onward)
    }

    static func path(_ state: VillageState) -> FamilyMarch {
        let scene = state.familyScene[0]
        let occupied = NeighbourPlan(state).bookings.filter { $0.site.lane.panel == scene.panel }
        return FamilyMarch(scene, day: state.lineage.day, avoiding: Set(occupied.map(\.site)))
    }

    static func shot(_ state: VillageState, _ kind: StoryKind, _ bundle: Bundle, directory: URL?,
                     name: String? = nil) async throws {
        let route = path(state), mark = route.lane.counter
        let offset: Int
        let range: Range<Int>
        switch kind {
        case .escort, .walk:
            offset = 545
            range = 462..<800
        case .wave, .traveller, .lanterns:
            offset = 750
            range = 570..<988
        case .rivalry:
            offset = 1000
            range = 640..<1150
        case .tea, .picnic, .feast, .fireside:
            offset = 871
            range = 620..<1140
        default:
            offset = 900
            range = 676..<1100
        }
        let focus = kind == .escort || kind == .walk ? route.tracks[0].position(route, at: offset).x : mark.x
        var first = state
        first.advance(directory == nil ? range.lowerBound : offset, streets: streets)
        precondition(first.valid)
        let stage = kind.gathering ? Pavement(mark.x, mark.y-0.16*mark.height, mark.height) : mark
        try await ReviewClip.draw(first, streets: streets, name: name ?? kind.rawValue, panel: route.scene.panel,
            stop: stage, center: focus, count: range.count/2, bundle: bundle, directory: directory)
    }
}

private extension FamilyTrack {
    func position(_ march: FamilyMarch, at offset: Int) -> Pavement {
        let tick = march.scene.start + offset
        return march.cue(self, at: tick).frame(self, at: tick).foot
    }
}
