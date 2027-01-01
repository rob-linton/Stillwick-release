import CoreGraphics

/// Four neighbours open out around the map without exchanging places.
struct AssemblyWalk {
    let tracks: [FamilyTrack]
    let travel: Int

    init(_ call: AssemblyCall, lane: NeighbourSite.Lane, people: [Villager],
         pages: [FamilyPage], day: Int) {
        let scales = people.map { FamilyPage.scale($0, on: day) }
        let offsets: [CGPoint] = scales.indices.map { i in
            let side: CGFloat = i.isMultiple(of: 2) ? 1 : -1
            switch call.occasion {
            case .council where (call.encounter != nil || call.fieldwork != nil) && i < 2:
                // Each speaker reaches a different brass catch. Account
                // for an elder's shorter stride and their lower wrist.
                return CGPoint(x: side * (31 + 44 * scales[i]), y: 102 * (scales[i]-1))
            case .council:
                return CGPoint(x: side * (i < 2 ? 75 : 163), y: i < 2 ? 0 : -19)
            case .notice where i == 1:
                return CGPoint(x: -90, y: -8)
            default:
                // Give, take and pin marks all use the wrist at (44, 102).
                return CGPoint(x: side * 44 * scales[i], y: 102 * (scales[i]-1))
            }
        }
        let front = offsets.map(\.x).max() ?? 0
        let gate = lane.gate
        let origin = Pavement(gate.x - front * lane.approach * gate.height/200, gate.y, gate.height)
        tracks = pages.indices.map { i in
            func spot(_ anchor: Pavement) -> Pavement {
                Pavement(anchor.x + offsets[i].x * lane.approach * anchor.height/200,
                         anchor.y + offsets[i].y * anchor.height/200, scales[i] * anchor.height)
            }
            let entry = spot(origin), stop = spot(lane.counter)
            let length = abs(entry.x - stop.x) / (0.2 * (entry.height + stop.height))
            return FamilyTrack(person: people[i], page: pages[i], index: i, entry: entry, stop: stop,
                               steps: max(1, Int(length.rounded())))
        }
        let distance = abs(origin.x - lane.counter.x) / (0.2 * (origin.height + lane.counter.height))
        travel = min(570, max(300, 14 + Int(distance * 60)))
    }

    static func lane(_ panel: StreetPanel, occupied: Set<NeighbourSite>, cart: Bool = false,
                     encounter: Bool = false) -> NeighbourSite.Lane {
        let site: NeighbourSite, point: Pavement
        switch panel {
        case .market:
            if cart {
                site = .square
                point = Pavement(1115, 957, 169)
            } else if occupied.contains(.square) {
                site = .bank
                point = Pavement(814, 926, 157)
            } else {
                site = .square
                point = Pavement(987, 957, 169)
            }
        case .east:
            if occupied.contains(.teaRoom) {
                site = .fishing
                point = Pavement(1318, 1357, 237)
            } else {
                site = .teaRoom
                point = Pavement(cart ? 2480 : 2275, 1379, 254)
            }
        case .west:
            if occupied.contains(.quay) {
                site = .postOffice
                point = Pavement(1190, 1255, 230)
            } else {
                site = .quay
                // Leave a gap beside the hanging bakery sign, clear of a
                // parked cart. Preserve older appointments on reload.
                point = Pavement(cart ? 2230 : encounter ? 1820 : 2040, 1376, 248)
            }
        }
        let road = site.lane
        return .init(panel, road.depth, road.gate, point, point, 1.72)
    }
}
