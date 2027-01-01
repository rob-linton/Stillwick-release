import Foundation
import CoreGraphics

/// A single file leaves a gate, opens out around the middle of the
/// pavement, then returns with the last walker now leading. The group
/// never reverses its order, even when children take more steps.
struct FamilyMarch {
    static let capacity = 5
    let scene: FamilyAppearance
    let lane: NeighbourSite.Lane
    let tracks: [FamilyTrack]
    let travel: Int

    init(_ scene: FamilyAppearance, day: Int, avoiding occupied: Set<NeighbourSite>) {
        self.scene = scene
        let pages = scene.costumes(on: day)
        if let assembly = scene.assembly {
            lane = AssemblyWalk.lane(scene.panel, occupied: occupied, cart: scene.cartAtMeeting,
                                     encounter: assembly.encounter != nil || assembly.fieldwork != nil)
            let route = AssemblyWalk(assembly, lane: lane, people: scene.people, pages: pages, day: day)
            tracks = route.tracks
            travel = route.travel
            return
        }
        if let gathering = scene.gathering {
            lane = GatheringSite.lane(gathering, occupied: occupied)
            let route = StoryWalk(.share, lane: lane, people: scene.people, pages: pages, day: day,
                                  atSite: true)
            tracks = route.tracks
            travel = route.travel
            return
        }
        if let place = scene.place {
            lane = PlaceSite.lane(place.kind, scene.panel)
            let route = PlaceWorkerWalk(place, lane: lane, scene: scene, pages: pages, day: day)
            tracks = route.tracks
            travel = route.travel
            return
        }
        let road = scene.post == .feed ? PostWalk.bank(scene.panel, occupied) : Self.road(scene.panel, occupied)
        lane = road
        if let action = scene.post, action != .visit {
            let route = PostWalk(scene, lane: road, pages: pages, day: day)
            tracks = route.tracks
            travel = route.travel
            return
        }
        if let kind = scene.post == .visit ? StoryKind.share : scene.story {
            let route = StoryWalk(kind, lane: road, people: scene.people, pages: pages, day: day)
            tracks = route.tracks
            travel = route.travel
            return
        }
        let center = road.counter
        let goodbye = scene.occasion == .funeral
        let order = CGFloat((pages.count-1)/2) * 0.48 + (goodbye ? 0.46 : 0.23)
        let gate = road.gate
        let start = Pavement(gate.x - road.approach * order * gate.height, gate.y, gate.height)
        let distance = abs(center.x - start.x)
        let strides = distance / (0.2 * (road.gate.height + center.height))
        travel = min(594, max(330, 14 + Int(strides * (scene.occasion == .funeral ? 74 : 61))))
        tracks = pages.enumerated().map { i, page in
            let person = scene.people[i]
            let scale = FamilyPage.scale(person, on: day)
            let leading = i.isMultiple(of: 2)
            let reaches = i < 2 && scale >= 0.9 && !goodbye
            let spacing: CGFloat = goodbye ? 0.46 : reaches ? 0.23 * scale : 0.23
            let row = CGFloat(i/2)
            let offset = (leading ? 1 : -1) * (spacing + row * 0.48) * road.approach
            func mark(_ p: Pavement) -> Pavement {
                let back = 0.038 * row + (reaches ? 0.51 * (1-scale) : 0)
                return Pavement(p.x + p.height * offset, p.y - p.height * back, p.height * scale)
            }
            // Even the leader of a five-person procession starts behind
            // the hedge or off canvas. Never materialize on the pavement.
            let entry = mark(start), stop = mark(center)
            let stride = (entry.height + stop.height) * 0.2
            let steps = max(1, Int((abs(entry.x-stop.x) / stride).rounded()))
            return FamilyTrack(person: person, page: page, index: i, entry: entry, stop: stop, steps: steps)
        }
    }

    /// Use the same depth silhouettes as the traders. Move a few paving
    /// stones towards the viewer for a larger group or a crowded street.
    private static func road(_ panel: StreetPanel, _ occupied: Set<NeighbourSite>) -> NeighbourSite.Lane {
        let site: NeighbourSite
        let stop: Pavement
        switch panel {
        case .market:
            if occupied.contains(.square) && occupied.contains(.bank) && !occupied.contains(.bridge) {
                // The cart repair can coincide with both the afternoon
                // cast and a delivery. Walk along the stone rail above.
                site = .bridge
                stop = Pavement(935, 581, 86)
            } else if occupied.contains(.square) {
                site = .bank
                stop = Pavement(802, 852, 143)
            } else {
                site = .square
                stop = Pavement(1020, 947, 167)
            }
        case .west:
            if occupied.contains(.quay) && occupied.contains(.postOffice) {
                // The angler and the post carrier can both be working at
                // noon. Keep the family clear of the passing loaf.
                site = .clock
                stop = Pavement(746, 1140, 205)
            } else if occupied.contains(.quay) {
                site = .postOffice
                stop = Pavement(1300, 1212, 226)
            } else {
                site = .quay
                stop = Pavement(2150, 1350, 246)
            }
        case .east:
            if occupied.contains(.fishing) {
                site = .teaRoom
                stop = Pavement(2320, 1378, 256)
            } else {
                site = .fishing
                stop = Pavement(1410, 1320, 237)
            }
        }
        let road = site.lane
        return .init(panel, road.depth, road.gate, road.stop, stop, road.z + 0.06)
    }
}

struct FamilyTrack: Equatable {
    let person: Villager
    let page: FamilyPage
    let index: Int
    let entry, stop: Pavement
    let steps: Int
}
