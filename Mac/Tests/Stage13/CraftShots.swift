/// The sound review and picture edit use appointments from the same
/// disposable village, including the approach direction and event tick.
enum CraftShots {
    static let streets = District(StreetPanel.allCases)
    static let range = 720..<1080

    struct Shot: Hashable {
        let kind: PlaceKind
        let action: PlaceAction
        let pair: Bool

        init(_ kind: PlaceKind, _ action: PlaceAction, pair: Bool = false) {
            self.kind = kind
            self.action = action
            self.pair = pair
        }

        var name: String { kind.rawValue + "-" + action.rawValue + (pair ? "-pair" : "") }
    }

    static let order: [Shot] = [
        .init(.bench, .prepare), .init(.bench, .build), .init(.bench, .finish),
        .init(.bench, .repair), .init(.bench, .visit, pair: true),
        .init(.garden, .prepare), .init(.garden, .build), .init(.garden, .tend),
        .init(.clock, .build), .init(.clock, .finish), .init(.library, .visit),
        .init(.pier, .visit), .init(.bakery, .visit), .init(.festival, .celebrate, pair: true)
    ]

    static func examples() -> [Shot: VillageState] {
        var shots = [Shot: VillageState]()
        var state = VillageState(seed: 71, streets: streets)
        state.setPace(.generations)
        for _ in 0..<(24*180) {
            if let scene = state.familyScene.first, let call = scene.place {
                let key = Shot(call.kind, call.action, pair: scene.people.count == 2)
                if shots[key] == nil { shots[key] = state }
                if shots.count == 41 { break }
            }
            state.advance(NeighbourShift.duration, streets: streets)
        }
        return shots
    }
}
