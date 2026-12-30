import CoreGraphics
import Foundation

/// The welcome and its flight use one booking. The passenger has already
/// left the living register on departure, so use the dated event's colours.
struct PassengerFlight: Equatable {
    let panel: StreetPanel
    let start, passenger, accent: Int
    let inbound: Bool

    init?(_ state: VillageState) {
        self.init(story: state.stories.current, lineage: state.lineage,
                  district: state.neighbourhood.district, tick: state.elapsed)
    }

    init?(story: StoryEvent?, lineage: Lineage, district: District, tick: Int) {
        start = tick / NeighbourShift.duration * NeighbourShift.duration
        if let story, story.kind == .traveller,
           let id = story.cast.last, let guest = lineage.person(id) {
            panel = story.street.panel
            passenger = id
            accent = guest.accent
            inbound = true
        } else if VillageDate(ticks: tick).hour == 16,
                  let event = lineage.events.first(where: { $0.kind == .departure }) {
            let streets = district.visible
            guard !streets.isEmpty else { return nil }
            panel = streets[event.subject % streets.count].panel
            passenger = event.subject
            accent = passenger < 18 ? event.appearance % 16 : event.appearance / 16
            inbound = false
        } else { return nil }
    }

    /// Enter and leave above the painting. Drift over the upper walk while
    /// the visitor meets their host. The outbound passage climbs earlier.
    var heading: CGFloat { (panel == .east) == inbound ? -1 : 1 }

    struct Pose {
        let anchor: CGPoint
        let scale, pitch, sway, pennant, lamp, spin: CGFloat
    }

    func pose(_ tick: Int) -> Pose {
        let size = StreetJourney.size(for: panel)
        let t = CGFloat(tick) / CGFloat(VillageClock.rate)
        func ease(_ x: CGFloat) -> CGFloat {
            let p = min(1, max(0, x))
            return p * p * (3 - 2 * p)
        }
        let lowering = 1 - ease(t / (inbound ? 11 : 8))
        let climbing = ease(inbound ? (t - 20) / 10 : (t - 14) / 16)
        let high = lowering + climbing
        let dock: CGPoint
        switch panel {
        case .market: dock = CGPoint(x: 0.553, y: 0.412)
        case .west: dock = CGPoint(x: 0.509, y: 0.335)
        case .east: dock = CGPoint(x: 0.365, y: 0.284)
        }
        let scale: CGFloat = (panel == .market ? 0.64 : 1.22) * (1 - 0.32 * high)
        let drift = 0.14 * (climbing - lowering) + (t - 15) * 0.0008
        // Take the narrow shaft of light beside the moored western post boat.
        let x = size.width * (dock.x + heading * drift * (panel == .west ? 0.086 : 1))
        let bob = scale * (4 * sin(1.09 * t) + 1.4 * sin(1.78 * t + 1.3))
        let y = size.height * (1 - dock.y + (dock.y + 0.13) * high) + bob
        let pitch = 0.014 * sin(t + 0.4) - 0.07 * sin(.pi * lowering) + 0.068 * sin(.pi * climbing)
        return Pose(anchor: CGPoint(x: x, y: y), scale: scale, pitch: pitch,
                    sway: 0.038 * sin(1.4 * t) - 0.64 * pitch,
                    pennant: 0.14 * sin(6.3 * t) + 0.044 * cos(10.2 * t),
                    lamp: 0.15 * sin(2.4 * t + 2) + 0.09 * sin(1.4 * t),
                    spin: 7.8 * t + 1.8 * sin(0.6 * t))
    }
}
