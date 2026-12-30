import CoreGraphics
import Foundation

/// Match the opposing wrists on the way in. A couple may be of different
/// ages. Offsetting both ends before the perspective interpolation keeps
/// the moving hands together even on streets with a steep approach.
struct PostWalk {
    let tracks: [FamilyTrack]
    let travel: Int

    init(_ scene: FamilyAppearance, lane: NeighbourSite.Lane, pages: [FamilyPage], day: Int) {
        let scales = scene.people.map { FamilyPage.scale($0, on: day) }
        let pair = scene.post == .together
        let front: CGFloat = pair ? 28 * scales[0] : 0
        let gate = lane.gate
        let origin = Pavement(gate.x - front * lane.approach * gate.height/200, gate.y, gate.height)
        tracks = pages.indices.map { i in
            let scale = scales[i]
            // Leader in the story book (-28, -92). Second palm (31, -103.5).
            let dx = i == 0 ? front : -31 * scale
            let dy = i == 0 ? 0 : 103.5 * scale - 92 * scales[0]
            func mark(_ base: Pavement) -> Pavement {
                Pavement(base.x + lane.approach * dx * base.height/200,
                         base.y + dy * base.height/200, scale * base.height)
            }
            let entry = mark(origin), stop = mark(lane.counter)
            let stride = 0.2 * (entry.height + stop.height)
            let steps = max(1, Int((abs(entry.x-stop.x)/stride).rounded()))
            return FamilyTrack(person: scene.people[i], page: pages[i], index: i,
                               entry: entry, stop: stop, steps: steps)
        }
        let pace = pair ? 68 : 60
        travel = min(598, 14 + (tracks.first?.steps ?? 1) * pace)
    }

    /// Approach the water even when a trader is already on the quay.
    static func bank(_ panel: StreetPanel, _ occupied: Set<NeighbourSite>) -> NeighbourSite.Lane {
        let site: NeighbourSite, mark: Pavement
        switch panel {
        case .west:
            site = .quay
            mark = Pavement(2820, 1375, 255)
        case .east:
            site = .fishing
            mark = occupied.contains(site) ? Pavement(1250, 1340, 235) : Pavement(1560, 1290, 237)
        case .market:
            site = .bank
            mark = occupied.contains(site) ? Pavement(739, 884, 152) : Pavement(855, 845, 149)
        }
        let road = site.lane
        return .init(panel, road.depth, road.gate, mark, mark, road.z + 0.06)
    }
}

extension FamilyMarch {
    func postCue(_ action: PostAction, _ track: FamilyTrack, at tick: Int) -> FamilyCue {
        if action == .visit { return storyCue(.share, track, at: tick) }
        if action == .together { return storyCue(.escort, track, at: tick) }
        let name = action == .reply ? "write" : action.rawValue
        let sequence = [(620 - travel, "outside"), (620, "walk"), (660, "stand"),
                        (1140, name), (1180, "turn"), (1180 + travel, "walk"),
                        (NeighbourShift.duration, "outside")]
        var start = scene.start
        for (offset, clip) in sequence {
            let end = scene.start + offset
            if tick < end {
                return FamilyCue(start: start, end: end, clip: clip, returning: start >= scene.start + 1180,
                                 exposures: clip == name ? 192 : 24)
            }
            start = end
        }
        preconditionFailure("Outing has ended")
    }
}
