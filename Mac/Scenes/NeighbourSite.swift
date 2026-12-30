import CoreGraphics

/// Foot marks in each painting's own grid. A visitor walks from the
/// entrance to the near side of the table, leaving room for the keeper.
struct Pavement: Equatable {
    let x, y, height: CGFloat
    init(_ x: CGFloat, _ y: CGFloat, _ height: CGFloat) {
        self.x = x
        self.y = y
        self.height = height
    }

    func between(_ other: Self, _ u: CGFloat) -> Self {
        Self(x + (other.x - x) * u, y + (other.y - y) * u, height + (other.height - height) * u)
    }
}

enum NeighbourSite: CaseIterable {
    case oven, fruitCart, bridge, teaRoom, fishing, clock, postOffice, quay, bank, square
    static let counters = allCases.filter { $0 != .bank && $0 != .square }

    struct Lane {
        let panel: StreetPanel
        let depth: WalkingPath.Depth
        let gate, stop, counter: Pavement
        let z: CGFloat
        var approach: CGFloat { stop.x > gate.x ? 1 : -1 }

        init(_ panel: StreetPanel, _ depth: WalkingPath.Depth, _ gate: Pavement,
             _ stop: Pavement, _ counter: Pavement, _ z: CGFloat) {
            self.panel = panel
            self.depth = depth
            self.gate = gate
            self.stop = stop
            self.counter = counter
            self.z = z
        }
    }

    var lane: Lane {
        switch self {
        case .oven:
            return Lane(.market, .route(.bakery), .init(163, 789, 132),
                        .init(379, 778, 139), .init(468, 756, 135), 0.45)
        case .fruitCart:
            return Lane(.market, .route(.hydrangeaStall), .init(510, 727, 103),
                        .init(686, 746, 124), .init(775, 759, 127), 0.4)
        case .bank:
            // The near path goes below the fruit seller and the post carrier.
            return Lane(.market, .route(.hydrangeaStall), .init(501, 767, 126),
                        .init(766, 821, 142), .init(861, 840, 148), 0.82)
        case .square:
            return Lane(.market, .route(.casks), .init(1640, 970, 176),
                        .init(1192, 934, 169), .init(1050, 936, 166), 1.25)
        case .bridge:
            return Lane(.market, .route(.bridgeEnd), .init(1302, 639, 88),
                        .init(927, 577, 86), .init(870, 591, 90), 0.25)
        case .teaRoom:
            return Lane(.east, .route(.teaGarden), .init(3500, 1372, 283),
                        .init(2835, 1355, 269), .init(2655, 1340, 252), 1.5)
        case .fishing:
            return Lane(.east, .route(.eastWall), .init(345, 1188, 208),
                        .init(1420, 1254, 228), .init(1603, 1260, 236), 0.7)
        case .clock:
            return Lane(.west, .route(.clockmaker), .init(214, 996, 168),
                        .init(673, 1094, 206), .init(808, 1122, 212), 0.65)
        case .postOffice:
            return Lane(.west, .route(.clockmaker), .init(268, 985, 175),
                        .init(1143, 1128, 212), .init(1322, 1157, 217), 0.63)
        case .quay:
            return Lane(.west, .route(.peaches), .init(3325, 1414, 273),
                        .init(2390, 1320, 246), .init(2215, 1308, 241), 0.7)
        }
    }

    /// Preferred shops before overflow pitches. Each side has a working
    /// counter and walking room even if it is the only exposed street.
    static func choices(for person: Neighbour) -> [Self] {
        switch person {
        case .baker: return [.oven, .teaRoom, .quay]
        case .fruit: return [.fruitCart, .quay, .teaRoom]
        case .post: return [.postOffice, .bridge, .teaRoom]
        case .fisher: return [.fishing, .quay, .fruitCart]
        case .elder: return [.quay, .fishing, .bridge]
        case .child: return [.oven, .clock, .teaRoom]
        case .merchant: return [.clock, .teaRoom, .fruitCart]
        case .tea: return [.teaRoom, .postOffice, .bridge]
        }
    }
}
