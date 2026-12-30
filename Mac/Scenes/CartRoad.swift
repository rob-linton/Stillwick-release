import CoreGraphics

/// The lane is fixed when the order is booked. Each crossing is hidden
/// behind the shop at the painted boundary. Losing a display mid-journey
/// cannot put the same cart on another street before the agreed time.
struct CartRoad: Equatable {
    enum Leg { case approach, counter, departure }
    let run: CartRun
    let panel: StreetPanel
    let leg: Leg
    let range: Range<Int>
    let entrance, stop, exit: Pavement
    let near, far: StreetDepth

    init?(_ run: CartRun, district: District, panel: StreetPanel) {
        let route = [StreetPanel.east, .market, .west].filter { district.visible.map(\.panel).contains($0) }
        guard let index = route.firstIndex(of: run.street.panel), let here = route.firstIndex(of: panel)
        else { return nil }
        let arriving = run.action == .haul || run.action == .breakdown
        let leaving = run.action == .haul || run.action == .resume
        let first = arriving && index > 0 ? 418 : 0
        let last = leaving && index < route.count - 1 ? 1382 : NeighbourShift.duration
        switch here - index {
        case -1 where arriving:
            leg = .approach
            range = 0..<first
        case 0:
            leg = .counter
            range = first..<last
        case 1 where leaving:
            leg = .departure
            range = last..<NeighbourShift.duration
        default: return nil
        }
        self.run = run
        self.panel = panel
        // Use the outer edge of the street, leaving the oven, quay and
        // work pitches clear. The route tapers as it recedes into the gate.
        switch panel {
        case .market:
            // The lane runs below the stone steps at the forge. Let
            // the cab appear over the lower frame before the wheels.
            entrance = Pavement(1740, 1071, 209)
            stop = Pavement(770, 945, 177)
            exit = Pavement(103, 784, 127)
            near = .casks
            far = .bakery
        case .east:
            entrance = Pavement(3680, 1400, 277)
            stop = Pavement(1950, 1382, 256)
            exit = Pavement(165, 1163, 202)
            near = .teaGarden
            far = .eastWall
        case .west:
            entrance = Pavement(3700, 1408, 279)
            stop = Pavement(1720, 1319, 239)
            exit = Pavement(144, 1024, 175)
            near = .peaches
            far = .clockmaker
        }
    }

    var enterEnd: Int { run.action == .breakdown ? 900 : 781 }
    var exitStart: Int { 1019 }

    func mask(inbound: Bool) -> WalkingPath.Depth {
        if panel == .market && !inbound {
            // The return passes behind the low wall as well as the
            // bakery posts. Use the apprentice's near-street silhouette.
            return .street
        }
        return .route(inbound ? near : far)
    }

    /// Switch between the two existing occlusion masks while the cart
    /// is on clear pavement. No extra street-sized texture is allocated.
    var middle: Int { leg == .counter ? NeighbourShift.midpoint : (range.lowerBound + range.upperBound) / 2 }

    func ground(at tick: Int) -> Pavement {
        let start = range.lowerBound, end = range.upperBound
        if leg != .counter {
            let t = CGFloat(tick - start) / CGFloat(end - start)
            return t < 0.5 ? entrance.between(stop, 2*t) : stop.between(exit, 2*t-1)
        }
        if tick < enterEnd && (run.action == .haul || run.action == .breakdown) {
            let t = CGFloat(max(0, tick-start)) / CGFloat(enterEnd-start)
            return entrance.between(stop, t + t*t - t*t*t)
        }
        if tick > exitStart && (run.action == .haul || run.action == .resume) {
            let t = CGFloat(min(end, tick) - exitStart) / CGFloat(end - exitStart)
            return stop.between(exit, t*t*(2-t))
        }
        return stop
    }

    // Integrate movement / local wheel radius on each straight, linearly
    // tapering lane. Refer both directions to the same pose at the stop.
    func spin(at mark: Pavement) -> CGFloat {
        let distance = (mark.x > stop.x ? -1.0 : 1.0) * hypot(mark.x-stop.x, mark.y-stop.y)
        let slope = (mark.height - stop.height) / stop.height
        let reduction = abs(slope) < 0.00001 ? 1 : log1p(slope) / slope
        return distance * reduction * 200 / (35 * stop.height)
    }
}
