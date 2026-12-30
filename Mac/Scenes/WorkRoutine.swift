import CoreGraphics

/// Only a successful solo booking owns a workstation. Keep paired trades,
/// errands and time at home on their normal road and counter drawings.
struct WorkRoutine: Equatable {
    enum Part: String, CaseIterable {
        case prepare, action, finish, station
        static let gestures: [Self] = [.prepare, .action, .finish]
        static let duration = 2 * VillageClock.rate
    }

    let person: Neighbour

    init?(_ person: Neighbour, in state: VillageState) {
        guard let order = state.neighbourhood.bookings.first(where: { $0.call.traveller == person }),
              !order.waiting else { return nil }
        switch order.call {
        case .bake, .harvest, .work(.merchant), .work(.post), .work(.tea), .work(.child), .work(.elder):
            self.person = person
        default: return nil
        }
    }

    static func hasStation(_ person: Neighbour) -> Bool {
        person != .elder && person != .child && person != .fisher
    }

    /// The equipment stands between the doorway and the working mark.
    /// Pass on the near side, then step back to the mark for the turn.
    /// Both directions follow the same pavement and horizontal stride.
    func passing(_ mark: Pavement, on visit: NeighbourPlan.Booking) -> Pavement {
        guard Self.hasStation(person) else { return mark }
        let stop = visit.target, height = stop.height * visit.scale
        let away = abs(mark.x - stop.x) / height
        let reach = min(1.8, abs(visit.site.lane.gate.x - stop.x) / height)
        guard away > 0, away < reach else { return mark }
        func ease(_ value: CGFloat) -> CGFloat {
            let u = min(1, max(0, value))
            return u * u * (3 - 2*u)
        }
        let aisle = stop.y + height * 0.105 * ease(away / 0.36)
        let weight = ease((reach - away) / (reach - 0.6))
        return Pavement(mark.x, mark.y + (aisle - mark.y) * weight, mark.height)
    }

    /// The harvest and oven open on settlement. Stagger independent
    /// activities so the workers do not all start and finish together.
    private var offset: Int {
        switch person {
        case .post: return -147
        case .tea: return -83
        case .child: return 153
        case .elder: return 90
        case .merchant: return 56
        default: return 0
        }
    }

    func cue(_ booking: NeighbourPlan.Booking, strides: Int, pace: Int, at tick: Int) -> NeighbourCue {
        let hour = booking.shift.start
        let middle = hour + NeighbourShift.midpoint + offset
        let page = Part.duration
        let first = middle - page*3/2
        let last = first + 3*page
        let turn = 30
        let walk = min(strides*pace+14, first-hour-turn, booking.shift.end-last)
        let arrival = first-turn-24
        let leave = last+30
        let enter = max(hour, arrival-walk)
        let exit = min(booking.shift.end, leave+walk)
        func part(_ from: Int, _ to: Int, _ name: String, back: Bool = false) -> NeighbourCue {
            NeighbourCue(booking: booking, start: from, end: to, clip: name, reversed: back, strides: strides)
        }
        if tick < enter { return part(hour, enter, "outside") }
        if tick < arrival { return part(enter, arrival, "walk") }
        if tick < arrival+turn { return part(arrival, arrival+turn, "turn") }
        if tick < first { return part(arrival+turn, first, "stand", back: true) }
        if tick < last {
            let index = (tick-first)/page
            let begin = first+index*page
            return part(begin, begin+page, Part.gestures[index].rawValue, back: true)
        }
        if tick < leave { return part(last, leave, "stand", back: true) }
        if tick < exit { return part(leave, exit, "walk", back: true) }
        return part(exit, booking.shift.end, "outside")
    }
}
