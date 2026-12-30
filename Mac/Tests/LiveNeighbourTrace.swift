import AppKit

/// Read presentation layers on the existing test samples. No instrumentation
/// is linked into either shipping component.
@MainActor struct LiveNeighbourTrace {
    private var panels = Set<StreetPanel>()
    private var previous = [String: CGPoint]()
    private var cells = [String: Set<CGRect>]()
    private var exchanges = Set<Int>()
    private var lit = Set<StreetPanel>()
    private var floats = Set<CGFloat>()
    private var lifted = Set<CGFloat>()
    private var work = [String: Set<CGRect>]()

    mutating func observe(_ views: [SkygardenView], _ state: VillageState) throws {
        var seen = Set<String>()
        for view in views {
            for root in view.layer?.sublayers ?? [] where !root.isHidden {
                guard let name = root.name else { continue }
                if name == "Stillwick.Day", root.sublayers?.first?.isHidden == false {
                    lit.insert(view.panel)
                }
                if name == "Stillwick.Fishing", let gear = root.sublayers?.first?.sublayers {
                    guard seen.insert(name).inserted else { throw Failure("Two fishing lines for one angler") }
                    for part in gear {
                        guard let pose = part.presentation(), pose.opacity > 0.5, pose.contents != nil else { continue }
                        if part.name == "Float" { floats.insert(pose.position.x) }
                        if part.name == "Trout" { lifted.insert(pose.position.y) }
                    }
                }
                if name.hasPrefix("Stillwick.Counter."), let prop = root.sublayers?.last,
                   !prop.isHidden, prop.presentation()?.contents != nil {
                    exchanges.insert(state.elapsed / NeighbourShift.duration)
                }
                guard name.hasPrefix("Stillwick.Neighbour."),
                      let sprite = root.sublayers?.first?.presentation(), sprite.contents != nil else { continue }
                guard seen.insert(name).inserted else { throw Failure("Duplicated \(name)") }
                cells[name, default: []].insert(sprite.contentsRect)
                // The job pages have eight columns and six rows. Sample
                // the actual presentation, independently of the plan.
                let rect = sprite.contentsRect
                if abs(rect.width - 1.0/8) < 0.001 && abs(rect.height - 1.0/6) < 0.001 {
                    work[name, default: []].insert(rect)
                }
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
        print("Distinct float positions", floats.count, "catch heights", lifted.count)
        let working = work.filter { $0.value.count >= 5 }.keys.sorted()
        print("Jobs with live drawings", working)
        for person in [Neighbour.post, .fruit, .baker] {
            guard working.contains("Stillwick.Neighbour." + person.rawValue) else {
                throw Failure("Missing workplace motion for " + person.rawValue)
            }
        }
        guard floats.count >= 5, lifted.count >= 2 else { throw Failure("Missing cast or catch") }
        guard moving.count >= 4, panels == active, lit == active, exchanges.isSuperset(of: [0, 1]),
              state.neighbourhood.letterDelivered, state.neighbourhood.market.imports > 0 else {
            throw Failure("Missing movement, light or booked exchange")
        }
    }
}
