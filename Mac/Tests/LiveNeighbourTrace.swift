import AppKit

/// Read presentation layers on the existing test samples. No instrumentation
/// is linked into either shipping component.
@MainActor struct LiveNeighbourTrace {
    private var panels = Set<StreetPanel>()
    private var previous = [String: CGPoint]()
    private var cells = [String: Set<CGRect>]()
    private var exchanges = Set<Int>()
    private var lit = Set<StreetPanel>()

    mutating func observe(_ views: [SkygardenView], _ state: VillageState) throws {
        var seen = Set<String>()
        for view in views {
            for root in view.layer?.sublayers ?? [] where !root.isHidden {
                guard let name = root.name else { continue }
                if name == "Stillwick.Day", root.sublayers?.first?.isHidden == false {
                    lit.insert(view.panel)
                }
                if name.hasPrefix("Stillwick.Counter."), let prop = root.sublayers?.last,
                   !prop.isHidden, prop.presentation()?.contents != nil {
                    exchanges.insert(state.elapsed / NeighbourShift.duration)
                }
                guard name.hasPrefix("Stillwick.Neighbour."),
                      let sprite = root.sublayers?.first?.presentation(), sprite.contents != nil else { continue }
                guard seen.insert(name).inserted else { throw Failure("Duplicated \(name)") }
                cells[name, default: []].insert(sprite.contentsRect)
                if let last = previous[name], abs(last.x - sprite.position.x) > 1 {
                    panels.insert(view.panel)
                }
                previous[name] = sprite.position
            }
        }
    }

    func verify(_ views: [SkygardenView], _ state: VillageState) throws {
        let active = Set(views.map(\.panel))
        let moving = cells.filter { $0.value.count > 3 }.keys.sorted()
        print("Neighbours moving on", panels, "morning light on", lit, "exchanges in hours", exchanges.sorted())
        print("Animated neighbours", moving)
        guard moving.count >= 4, panels == active, lit == active, exchanges.isSuperset(of: [0, 1]),
              state.neighbourhood.letterDelivered, state.neighbourhood.market.imports > 0 else {
            throw Failure("Missing movement, light or booked exchange")
        }
    }
}
