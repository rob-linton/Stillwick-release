import CoreGraphics

/// Meeting geometry belongs to a booking, so a pause, a handoff or a
/// finished transfer never changes where two people are standing.
enum SocialMeeting: Equatable {
    case supper, riverside, gift, pupil

    static func encounter(_ host: Neighbour, shift: NeighbourShift) -> Self? {
        guard shift.host else { return nil }
        if shift.task == .visit { return host == .tea ? .supper : .riverside }
        if host == .elder && shift.partner == .baker && shift.task == .work { return .gift }
        return nil
    }

    func mark(for visit: NeighbourPlan.Booking) -> Pavement {
        let lane = visit.site.lane, c = lane.counter
        if visit.keeper { return c }
        let gap: CGFloat
        switch self {
        case .supper: gap = 0.75
        case .riverside: gap = 0.41
        case .pupil: gap = 0.90
        case .gift: gap = 0.25 * (visit.scale + NeighbourPlan.Booking.scale(of: .elder))
        }
        let near: CGFloat = self == .riverside || self == .pupil ? 0.05 : self == .gift ? 0.025 : 0
        return Pavement(c.x-lane.approach*gap*c.height, c.y+near*c.height, c.height)
    }

    /// Travel in company. Measure individual stride counts against the same
    /// eased horizontal route, leaving room for the smaller person's steps.
    func gate(for visit: NeighbourPlan.Booking) -> Pavement {
        let lane = visit.site.lane, gate = lane.gate
        guard self != .pupil, !visit.keeper else { return gate }
        let c = lane.counter, t = mark(for: visit)
        return Pavement(gate.x + (t.x-c.x)*gate.height/c.height,
                         gate.y + (t.y-c.y)*gate.height/c.height, gate.height)
    }

    func cue(_ visit: NeighbourPlan.Booking, strides: Int, at tick: Int) -> NeighbourCue {
        let lane = visit.site.lane
        let width = abs(lane.counter.x - lane.gate.x)
        let distance = width / (0.2 * (lane.counter.height + lane.gate.height))
        let span = min(540, max(180, Int(distance * (self == .riverside ? 73 : 60)) + 14))
        let start = visit.shift.start, host = visit.keeper
        var cursor = start
        var match: NeighbourCue?
        func until(_ t: Int, _ clip: String, _ back: Bool = false) {
            let end = start + t
            if cursor <= tick && tick < end {
                match = NeighbourCue(booking: visit, start: cursor, end: end, clip: clip,
                                     reversed: back, strides: strides)
            }
            cursor = end
        }
        let arrive = self == .pupil ? 630 : 540
        let leave = self == .pupil ? 1170 : 1260
        until(arrive-span, "outside")
        until(arrive, "walk")
        // The elder faces the river after answering the child's wave.
        let waves = visit.shift.friendly || Person(visit.person).character.sociability > 6
        switch self {
        case .supper:
            until(570, host ? "turn" : "stand")
            until(660, waves ? "wave" : "watch", host)
            until(750, "sit", host)
            if host {
                until(840, "listen", true)
                until(960, "sip", true)
            } else {
                until(870, "sip")
                until(960, "listen")
            }
            until(1050, "listen", host)
            until(1140, "rise", host)
            until(1230, waves ? "wave" : "watch", host)
            until(1260, host ? "stand" : "turn", host)
        case .riverside:
            until(570, host ? "turn" : "stand")
            until(660, host ? "watch" : "wave", host)
            if host {
                until(780, "talk", true)
                until(810, "turn", true)
            } else {
                until(750, "watch")
                until(810, "stand")
            }
            until(900, "watch")
            until(990, "watch")
            if host {
                until(1020, "turn")
                until(1110, "watch", true)
                until(1230, "talk", true)
                until(1260, "stand", true)
            } else {
                until(1110, "talk")
                until(1200, "watch")
                until(1230, "stand")
                until(1260, "turn")
            }
        case .gift:
            until(570, host ? "turn" : "stand")
            until(660, host ? "watch" : "wave", host)
            if host {
                until(750, "watch", true)
                until(870, "talk", true)
            } else {
                until(780, "talk")
                until(870, "watch")
            }
            until(930, "offer", host)
            until(1020, host ? "wave" : "watch", host)
            until(1140, "stand", host)
            until(1230, host ? "watch" : "wave", host)
            until(1260, host ? "stand" : "turn", host)
        case .pupil:
            until(720, "wave")
            until(810, "watch")
            until(900, "watch")
            until(990, "watch")
            until(1110, "talk")
            until(1140, "stand")
            until(1170, "turn")
        }
        until(leave+span, "walk", true)
        until(NeighbourShift.duration, "outside")
        return match!
    }
}
