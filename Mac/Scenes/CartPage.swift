import Foundation

/// The engine drawings are shared across streets. The 129 poses of the
/// carpenter are needed on one street and only for the fitting appointment.
enum CartPage: Hashable {
    case wagon, mender
    var name: String { self == .wagon ? "Cart" : "Family-mender" }
    var clips: Set<String> {
        switch self {
        case .wagon: return ["engine", "bed", "spoke", "collar", "flour", "iron", "fruit",
                            "grain", "marker", "puff", "gleam"]
        case .mender: return ["stand", "walk", "turn", "kneel", "reach", "drive", "inspect"]
        }
    }

    static func pages(_ state: VillageState, visible: Set<StreetPanel>) -> [Self] {
        guard let run = state.neighbourhood.cartRun else { return [] }
        let offset = state.elapsed - run.start
        guard (0..<NeighbourShift.duration).contains(offset) else { return [] }
        if run.action == .fit && visible.contains(run.street.panel) { return [.wagon, .mender] }
        if run.action == .forge && visible.contains(.market) { return [.wagon] }
        for panel in visible {
            if let pass = CartRoad(run, district: state.neighbourhood.district, panel: panel),
               pass.range.overlaps(offset..<(offset + VillageClock.rate)) { return [.wagon] }
        }
        return []
    }
}
