import CoreGraphics

/// All coordinates use the same 200-unit ground as PlaceSite. The walking
/// book is also the work book. Rejoining an hour needs no separate pose
/// state, even after the scaffolding has come down at the midpoint.
struct PlaceWorkerWalk {
    let tracks: [FamilyTrack]
    let travel: Int

    init(_ call: PlaceCall, lane: NeighbourSite.Lane, scene: FamilyAppearance, pages: [FamilyPage], day: Int) {
        let offsets = pages.indices.map { i in
            let person = scene.people[i]
            return Self.offset(call, index: i, count: pages.count, stage: person.stage(on: day),
                               scale: FamilyPage.scale(person, on: day))
        }
        let front = offsets.map(\.x).max() ?? 0
        tracks = pages.indices.map { i in
            let person = scene.people[i], scale = FamilyPage.scale(person, on: day)
            let delta = offsets[i]
            func mark(_ base: Pavement, _ x: CGFloat) -> Pavement {
                Pavement(base.x + lane.approach * x * base.height/200,
                         base.y + delta.y * base.height/200, scale * base.height)
            }
            let entry = mark(lane.gate, delta.x - front), stop = mark(lane.counter, delta.x)
            let stride = 0.2 * (entry.height + stop.height)
            let steps = max(1, Int((abs(entry.x-stop.x)/stride).rounded()))
            return FamilyTrack(person: person, page: pages[i], index: i, entry: entry, stop: stop, steps: steps)
        }
        let length = abs(lane.gate.x-lane.counter.x)
        let strides = length / (0.2 * (lane.gate.height + lane.counter.height))
        travel = min(598, max(180, 14 + Int(strides * 60)))
    }

    static func offset(_ call: PlaceCall, index: Int, count: Int, stage: LifeStage, scale: CGFloat) -> CGPoint {
        let side: CGFloat = index == 0 ? 1 : -1
        if call.action == .celebrate {
            // Keep the handle at height 106. The shortest children reach up.
            // Correct the remaining fraction as the child grows between books.
            let model: CGFloat
            switch stage {
            case .child, .infant: model = 0.65
            case .adolescent: model = 0.855
            case .adult: model = 1
            case .elder: model = 0.91
            }
            let wrist = (10600/model).rounded()/100
            return CGPoint(x: side*44*scale, y: wrist*scale-106)
        }
        if call.action == .visit {
            switch call.kind {
            case .bench: return CGPoint(x: count == 1 ? 12*scale : side*38*scale, y: 0)
            case .library: return CGPoint(x: -31-42*scale, y: 0)
            case .garden, .pier: return CGPoint(x: -54-36*scale, y: 0)
            default: return CGPoint(x: -41-44*scale, y: 0)
            }
        }
        // A mallet finds the pin twelve units towards the gate. The low
        // drawings clear the bent knee. Taller fittings are worked standing.
        let low = ["measure", "dig", "plant", "saw", "drive", "sand"]
        let crouching = low.contains(PlaceWorkerPage.clip(call, index, count: count))
        // The gate's plaque is only 26 units wide. Work across its middle.
        if !crouching && call.kind == .festival { return CGPoint(x: -34*scale, y: 0) }
        let reach: CGFloat = crouching ? 57 : 42
        return CGPoint(x: -12-reach*scale, y: 0)
    }
}

extension FamilyMarch {
    func placeCue(_ call: PlaceCall, _ track: FamilyTrack, at tick: Int) -> FamilyCue {
        let lead = tracks.count == 2 && track.index == 0
        let work = PlaceWorkerPage.clip(call, track.index, count: tracks.count)
        let sequence = [(620-travel, "outside", false), (620, "walk", false),
                        (660, lead ? "turn" : "stand", false), (1140, work, lead),
                        (1180, lead ? "stand" : "turn", lead), (1180+travel, "walk", true),
                        (NeighbourShift.duration, "outside", true)]
        var start = scene.start
        for (offset, clip, back) in sequence {
            let end = scene.start + offset
            if tick < end {
                return FamilyCue(start: start, end: end, clip: clip, returning: back, exposures: 192)
            }
            start = end
        }
        preconditionFailure("Place appointment has ended")
    }
}
