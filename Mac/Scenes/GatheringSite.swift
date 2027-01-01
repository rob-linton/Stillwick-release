import CoreGraphics

/// Stand on the paving in front of the actual site. At the flower wall
/// leave an extra step for the neighbour further back. At the quays the
/// same offset keeps those feet off the coping stones and out of the river.
enum GatheringSite {
    static func lane(_ call: CollectiveCall, occupied: Set<NeighbourSite>) -> NeighbourSite.Lane {
        let panel = call.street.panel
        let path = PlaceSite.lane(call.kind, panel)
        let pin = path.counter
        let mark: Pavement
        var gate = path.gate
        var mask = path.depth
        switch panel {
        case .market:
            if pin.x < 750 {
                // The oven's approach is behind a low wall. Take the same
                // route in front of it as a visiting production worker.
                gate = Pavement(130, 848, 146)
                mask = .street
            }
            // Meet below the fruit cart, far enough left that a delivery
            // wagon cannot hide the plan as the readers exchange it.
            if call.kind == .library && occupied.contains(.fruitCart) {
                mark = Pavement(584, 923, 146)
            } else {
                mark = Pavement(max(668, pin.x), min(965, pin.y + 68), max(138, pin.height))
            }
        case .west:
            // Stop short of the post counter. The queue and the wagon
            // are both to the right of the library approach.
            if call.kind == .library && occupied.contains(.postOffice) {
                mark = Pavement(1040, 1220, 215)
            } else {
                mark = Pavement(pin.x, min(1388, pin.y + 86), pin.height + 6)
            }
        case .east:
            mark = Pavement(pin.x, min(1380, pin.y + 91), pin.height + 6)
        }
        return .init(panel, mask, gate, mark, mark, 1.68)
    }
}
