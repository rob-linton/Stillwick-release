import CoreGraphics

/// Stand on the paving in front of the actual site. At the flower wall
/// leave an extra step for the neighbour further back. At the quays the
/// same offset keeps those feet off the coping stones and out of the river.
enum GatheringSite {
    static func lane(_ call: CollectiveCall) -> NeighbourSite.Lane {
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
            mark = Pavement(max(668, pin.x), min(965, pin.y + 68), max(138, pin.height))
        case .west:
            mark = Pavement(pin.x, min(1388, pin.y + 86), pin.height + 6)
        case .east:
            mark = Pavement(pin.x, min(1380, pin.y + 91), pin.height + 6)
        }
        return .init(panel, mask, gate, mark, mark, 1.68)
    }
}
