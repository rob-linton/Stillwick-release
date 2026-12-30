import CoreGraphics

/// Work from a fixed mark 67 units from the hub. The forward shoe stays
/// planted while the knee comes down, the mallet strikes, and he rises.
struct CartMender {
    let lane: NeighbourSite.Lane
    let steps, walk: Int

    init(_ road: CartRoad) {
        let base = road.stop
        let foot = Pavement(base.x + 132 * base.height / 200, base.y + 2 * base.height / 200, base.height)
        lane = .init(road.panel, .route(road.near), road.entrance, foot, foot, 1.89)
        let stride = (road.entrance.height + foot.height) * 0.2
        steps = max(1, Int((abs(road.entrance.x-foot.x) / stride).rounded()))
        walk = min(528, 14 + 61*steps)
    }

    func cue(at offset: Int) -> FamilyCue {
        // Keys are local to this hour. The half-hour tick is the last
        // strike, with time for the carpenter to check the fit afterwards.
        let schedule = [(570-walk, "outside"), (570, "walk"), (640, "kneel"),
                        (720, "reach"), (780, "drive"), (860, "drive"), (940, "drive"),
                        (1030, "inspect"), (1090, "reach"), (1160, "kneel"),
                        (1190, "turn"), (1190+walk, "walk"), (1800, "outside")]
        var start = 0
        for (end, clip) in schedule {
            if offset < end { return .init(start: start, end: end, clip: clip, returning: start >= 1190) }
            start = end
        }
        preconditionFailure("Unbooked repair")
    }

    func frame(_ cue: FamilyCue, at tick: Int, cells: Int) -> NeighbourCue.Frame {
        let offset = tick-cue.start, length = cue.end-cue.start
        if cue.clip == "walk" {
            return .walk(from: lane.gate, to: lane.stop, steps: steps, reversed: cue.returning,
                         offset: offset, length: length)
        }
        let index = min(cells-1, offset*cells/length)
        let reverse = (cue.clip == "kneel" || cue.clip == "reach") && cue.start >= 1030
        return .init(foot: lane.stop, index: reverse ? cells-index-1 : index)
    }
}
