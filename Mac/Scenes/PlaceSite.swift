import CoreGraphics

/// Shared marks for the scenery, workers and visitors. Counter is the
/// centre of the footprint, stop its near side. All eight fit one street.
enum PlaceSite {
    static func lane(_ kind: PlaceKind, _ panel: StreetPanel) -> NeighbourSite.Lane {
        let path: NeighbourSite, foot: Pavement
        switch panel {
        case .market:
            switch kind {
            case .bakery:   (path, foot) = (.oven,      .init(543, 856, 140))
            case .library:  (path, foot) = (.oven,      .init(619, 818, 132))
            case .garden:   (path, foot) = (.oven,      .init(599, 937, 151))
            case .bench:    (path, foot) = (.bank,      .init(774, 918, 151))
            case .clock:    (path, foot) = (.fruitCart, .init(854, 737, 118))
            case .pier:     (path, foot) = (.square,    .init(974, 874, 140))
            case .tree:     (path, foot) = (.square,    .init(1142, 915, 146))
            case .festival: (path, foot) = (.square,    .init(1299, 944, 150))
            }
        case .west:
            switch kind {
            case .clock:    (path, foot) = (.clock,      .init(817, 1089, 200))
            case .garden:   (path, foot) = (.clock,      .init(1098, 1121, 207))
            case .library:  (path, foot) = (.postOffice, .init(1332, 1165, 211))
            case .bench:    (path, foot) = (.postOffice, .init(1550, 1207, 221))
            case .bakery:   (path, foot) = (.quay,       .init(2035, 1266, 228))
            case .festival: (path, foot) = (.quay,       .init(2252, 1285, 238))
            case .pier:     (path, foot) = (.quay,       .init(2493, 1292, 242))
            case .tree:     (path, foot) = (.quay,       .init(2759, 1341, 253))
            }
        case .east:
            switch kind {
            case .bakery:   (path, foot) = (.fishing, .init(855, 1092, 190))
            case .library:  (path, foot) = (.fishing, .init(1064, 1147, 208))
            case .festival: (path, foot) = (.fishing, .init(1262, 1194, 217))
            case .clock:    (path, foot) = (.fishing, .init(1473, 1240, 228))
            case .pier:     (path, foot) = (.fishing, .init(1689, 1260, 235))
            case .bench:    (path, foot) = (.teaRoom, .init(2068, 1308, 243))
            case .garden:   (path, foot) = (.teaRoom, .init(2350, 1302, 244))
            case .tree:     (path, foot) = (.teaRoom, .init(2647, 1298, 240))
            }
        }
        let lane = path.lane
        // Enter from just behind the wall, shop or produce stand on long walks.
        let gate: Pavement
        switch path {
        case .postOffice: gate = .init(451, 1136, 221)
        case .quay: gate = .init(3183, 1400, 265)
        case .fishing: gate = .init(567, 1228, 221)
        case .teaRoom: gate = .init(3265, 1372, 271)
        default: gate = lane.gate
        }
        let side: CGFloat = lane.gate.x < foot.x ? -1 : 1
        let stop = Pavement(foot.x + side*foot.height*0.265, foot.y, foot.height)
        return .init(panel, lane.depth, gate, stop, foot, lane.z)
    }
}
