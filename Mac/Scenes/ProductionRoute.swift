import CoreGraphics

extension ProductionShift {
    var page: FamilyPage {
        switch kind {
        case .sow: return .outfit("sower")
        case .harvest: return .outfit("reaper")
        case .mill: return .outfit("miller")
        case .mend: return .outfit("tailor")
        case .wedding: return .outfit("embroiderer")
        case .clothes: return .outfit("apron")
        case .stall: return .outfit("joiner")
        }
    }

    static func clips(_ name: String) -> Set<String> {
        if name.hasPrefix("Family-place-") { return PlaceWorkerPage.clips(name) }
        if name.hasPrefix("Family-post-") { return PostPage.clips(name) }
        if name.hasPrefix("Family-story-") { return FamilyPage.storyClips }
        switch name {
        case "Family-sower", "Family-reaper", "Family-miller", "Family-tailor", "Family-embroiderer",
             "Family-apron", "Family-joiner":
            return ["stand", "walk", "turn", "teach"]
        default: return FamilyPage.clips
        }
    }
}

/// Use a free edge of the lane. Travel, each stroke and departure share
/// the hour of the booking, including an interruption at the handover.
struct ProductionRoute {
    let job: ProductionShift
    let lane: NeighbourSite.Lane
    let steps: Int
    let travel: Int

    init(_ job: ProductionShift, avoiding busy: Set<NeighbourSite>, family: Bool) {
        self.job = job
        let site: NeighbourSite
        let stop: Pavement
        switch job.street {
        case .market:
            if job.kind == .stall && !busy.contains(.fruitCart) {
                site = .fruitCart
                stop = Pavement(779, 759, 127)
            } else if !busy.contains(.bank) && !busy.contains(.fruitCart) && (!family || !busy.contains(.square)) {
                site = .bank
                stop = Pavement(737, 854, 151)
            } else {
                // Walk out from behind the low wall rather than across
                // the forge steps. Leave the market counter unobscured.
                site = .oven
                stop = Pavement(606, 934, 165)
            }
        case .east:
            if !busy.contains(.teaRoom) {
                site = .teaRoom
                stop = Pavement(2830, 1388, 255)
            } else {
                site = .fishing
                stop = Pavement(1060, 1330, 219)
            }
        case .west:
            if !busy.contains(.clock) {
                site = .clock
                stop = Pavement(838, 1156, 211)
            } else {
                site = .quay
                stop = Pavement(2870, 1390, 249)
            }
        }
        let road = site.lane
        let foreground = site == .oven
        let gate = foreground ? Pavement(130, 848, 146) : road.gate
        lane = .init(job.street.panel, foreground ? .street : road.depth, gate, stop, stop,
                     foreground ? 1.22 : road.z + 0.035)
        let length = abs(gate.x - stop.x)
        steps = max(1, Int((length / (0.2 * (gate.height + stop.height))).rounded()))
        travel = min(595, 14 + steps * 63)
    }

    func cue(at tick: Int) -> FamilyCue {
        let offset = tick - job.start
        var first = 0
        let sequence = [(620-travel, "outside"), (620, "walk"), (647, "stand"),
                        (767, "teach"), (840, "stand"), (960, "teach"), (996, "stand"),
                        (1116, "teach"), (1148, "stand"), (1178, "turn"),
                        (1178+travel, "walk"), (NeighbourShift.duration, "outside")]
        for (end, name) in sequence {
            if offset < end {
                return FamilyCue(start: job.start+first, end: job.start+end, clip: name, returning: first >= 1178)
            }
            first = end
        }
        preconditionFailure("Production route requested after the shift")
    }

    func frame(_ cue: FamilyCue, at tick: Int) -> NeighbourCue.Frame {
        let dt = tick - cue.start, span = cue.end - cue.start
        if cue.clip == "walk" {
            return .walk(from: lane.gate, to: lane.stop, steps: steps,
                         reversed: cue.returning, offset: dt, length: span)
        }
        let count = cue.clip == "teach" ? 48 : cue.clip == "turn" ? 12 : 1
        return .init(foot: lane.stop, index: min(count - 1, dt * count / span))
    }
}
