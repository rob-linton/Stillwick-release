import Foundation

struct StreetPose {
    let frame: Delivery.Frame
    let depth: StreetDepth
}

/// Materialise only the booked journey, using the same sprite cells as the
/// original market. The presenter samples this once to build CA keyframes.
struct StreetJourney {
    static let fps = 60
    static func duration(to panel: StreetPanel) -> TimeInterval {
        StreetTimes.duration(to: panel)
    }

    static func size(for panel: StreetPanel) -> CGSize {
        panel == .market ? CGSize(width: 1584, height: 992) : CGSize(width: 3440, height: 1440)
    }

    private let poses: [StreetPose?]
    let itinerary: [VillagePlace]

    init(to panel: StreetPanel, route: Delivery) {
        let west = panel == .west
        guard panel != .market, route.fps == Self.fps, route.frames.count == 4442,
            let path = VillageMap.path(from: west ? .bakery : .forge, to: west ? .postOffice : .river)
        else {
            poses = []
            itinerary = []
            return
        }
        itinerary = path + path.dropLast().reversed()
        let trip = west ? WestWalk.plan : EastWalk.plan
        poses = trip.frames(route, count: Int((Self.duration(to: panel) * Double(Self.fps)).rounded()))
    }

    /// Nil during the short passage through a shop, and on every other street.
    /// No duplicate traveller when clocks agree on the crossing instant.
    func sample(at seconds: TimeInterval, on panel: StreetPanel) -> StreetPose? {
        guard seconds >= 0, seconds * Double(Self.fps) <= Double(poses.count - 1) else { return nil }
        let index = Int(seconds * Double(Self.fps) + 1e-7)
        guard let pose = poses[index], pose.depth.panel == panel else { return nil }
        return pose
    }
}
