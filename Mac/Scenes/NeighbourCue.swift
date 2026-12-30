import CoreGraphics

/// A route is made of finite gestures. Sampling any tick (including a
/// first frame after a host handoff) needs no history from the renderer.
struct NeighbourCue: Equatable {
    let booking: NeighbourPlan.Booking
    let start, end: Int
    let clip: String
    let reversed: Bool
    let strides: Int

    private var lane: NeighbourSite.Lane { booking.site.lane }
    private var target: Pavement { booking.target }
    var facing: CGFloat { lane.approach * (reversed ? -1 : 1) }
    var station: NeighbourPage? {
        guard let job = booking.job, WorkRoutine.hasStation(job.person), clip != "outside",
              WorkRoutine.Part(rawValue: clip) == nil else { return nil }
        return .job(job.person, .station)
    }
    /// The same oven, parcels, cues and hand registration. Only the
    /// person in the drawing changes after Pip takes over the bakery.
    var drawing: NeighbourPage { booking.pipAtOven ? .successor(page) : page }

    var page: NeighbourPage {
        if booking.meeting != nil {
            switch clip {
            case "talk", "watch", "wave", "offer": return .social(booking.person)
            case "sit", "sip", "listen", "rise": return .salon(booking.person)
            default: return .road(booking.person)
            }
        }
        if let job = booking.job {
            if let part = WorkRoutine.Part(rawValue: clip) { return .job(job.person, part) }
            return .road(job.person)
        }
        if booking.fishing != nil {
            return clip == "cast" || clip == "watch" || clip == "haul" ? .river : .road(.fisher)
        }
        return booking.keeper && clip != "walk" && clip != "turn" ? .shop(booking.person) : .road(booking.person)
    }
    struct Frame {
        let foot: Pavement
        let index: Int
    }

    func frame(at tick: Int) -> Frame {
        let offset = min(end - start, max(0, tick - start))
        var mark = target
        let index: Int
        if clip == "walk" {
            let gate = booking.meeting?.gate(for: booking) ?? lane.gate
            let travel = Frame.walk(from: gate, to: target, steps: strides, reversed: reversed,
                                    offset: offset, length: end - start)
            mark = travel.foot
            index = travel.index
            if let job = booking.job {
                mark = job.passing(mark, on: booking)
            } else if booking.site == .bridge {
                let u = (mark.x - gate.x) / (target.x - gate.x)
                mark = Pavement(mark.x, mark.y - 4*25*u*(1-u), mark.height)
            }
        } else if clip == "work" || clip == "idle" || clip == "greet" || (clip == "watch" && booking.fishing != nil) {
            let cells = clip == "greet" ? 24 : 48
            let cycles = max(1, Int((Double(end-start)*24 / Double(cells * VillageClock.rate)).rounded()))
            index = min(cycles*cells - 1, offset * cycles*cells / (end-start))
        } else if clip == "haul" {
            index = Int(FishingTrip.haulPhase(offset))
        } else {
            index = min(max(0, end-start-1), offset) * 24 / VillageClock.rate
        }
        return Frame(foot: Pavement(mark.x, mark.y, mark.height * booking.scale), index: index)
    }
}

extension NeighbourCue.Frame {
    /// Ease motion and both feet together, taking whole strides on a
    /// path whose perspective changes the distance covered by each step.
    static func walk(from gate: Pavement, to target: Pavement, steps: Int,
                     reversed: Bool, offset: Int, length: Int) -> Self {
        let t = CGFloat(offset) / CGFloat(length)
        let ramp = min(0.16, 14 / CGFloat(length))
        let u = t < ramp ? t*t/(2*ramp) :
            t > 1-ramp ? 1-ramp-(1-t)*(1-t)/(2*ramp) : t-ramp/2
        let phase = min(1, max(0, u / (1-ramp)))
        let p = reversed ? 1-phase : phase
        let slope = log(target.height / gate.height)
        let distance = abs(slope) < 0.0001 ? p : expm1(p*slope) / expm1(slope)
        return Self(foot: gate.between(target, distance), index: Int(phase * CGFloat(steps * 24)) % 24)
    }
}

extension NeighbourPlan.Booking {
    var target: Pavement {
        if let meeting { return meeting.mark(for: self) }
        let lane = site.lane
        guard !keeper else { return lane.counter }
        guard let partner = shift.partner, shift.task != .visit else { return lane.stop }
        // Two open palms meet at full reach. Keep both walkers on the
        // same cobble even when a smaller customer approaches the stall.
        let c = lane.counter, gap = 0.25 * (Self.scale(of: partner) + scale) * c.height
        return Pavement(c.x - lane.approach * gap, c.y + 0.025*c.height, c.height)
    }

    // Each salon drawing has the same saucer and seat registration.
    var scale: CGFloat { meeting == .supper ? 1 : growth ?? Self.scale(of: person) }
    static func scale(of person: Neighbour) -> CGFloat {
        switch person {
        case .child: return 0.69
        case .elder: return 0.89
        case .fruit, .tea: return 0.96
        case .merchant, .fisher: return 1.05
        default: return 1
        }
    }

    private var pace: Int {
        switch person {
        case .child: return 43
        case .elder: return 73
        case .post: return 49
        case .merchant, .baker: return 63
        default: return 57
        }
    }

    func cue(at tick: Int) -> NeighbourCue {
        let lane = site.lane
        let stride = (lane.gate.height + target.height) * 0.2 * scale
        let gate = meeting?.gate(for: self) ?? lane.gate
        let steps = max(1, Int((abs(target.x - gate.x) / stride).rounded()))
        if let meeting { return meeting.cue(self, strides: steps, at: tick) }
        if let fishing { return fishing.cue(self, strides: steps, at: tick) }
        if let job { return job.cue(self, strides: steps, pace: pace, at: tick) }
        let visit = shift.partner != nil && !shift.host
        // Keep the keeper a few paces ahead of a caller on the way in.
        let delay = visit ? min(560, max(160, 768 - steps * pace)) : 0
        let travel = min((keeper ? 738 : 772) - delay, steps * pace + 14)
        let arrival = shift.start + delay + travel
        let departure = shift.end - delay - travel
        let middle = shift.start + NeighbourShift.midpoint
        var lower = shift.start
        var result: NeighbourCue?
        func until(_ upper: Int, _ clip: String, back: Bool = false) {
            guard lower < upper, result == nil else { return }
            if tick < upper {
                result = NeighbourCue(booking: self, start: lower, end: upper, clip: clip,
                                      reversed: back, strides: steps)
            }
            lower = upper
        }
        if shift.task == .home || (!keeper && shift.partner == nil) {
            // An unaccompanied errand has a brief look back at the lane.
            // No greeting or imaginary customer is needed.
            let begin = shift.start + (shift.start / NeighbourShift.duration * 37 + steps * 11) % 127
            let turn = begin + travel + 74
            until(begin, "outside")
            until(begin + travel, "walk")
            until(turn, "stand")
            until(turn + 30, "turn")
            until(turn + 52, "stand", back: true)
            until(turn + 52 + travel, "walk", back: true)
            until(shift.end, "outside")
            return result!
        }
        until(shift.start + delay, "outside")
        until(arrival, "walk")
        if keeper {
            until(arrival + 30, "turn")
            if middle - 368 - lower >= 90 { until(middle - 368, "work", back: true) }
            if middle - 126 - lower >= 90 { until(middle - 126, "idle", back: true) }
        }
        if shift.friendly {
            until(middle - 126, "stand", back: keeper)
            until(middle - 66, "greet", back: keeper)
        }
        let solo = keeper && !shift.host
        let trade = shift.partner != nil && shift.task != .visit && shift.task != .wait
        let greeting = middle - (trade ? 30 : solo ? 55 : keeper ? 22 : 38)
        until(greeting, "stand", back: keeper)
        let gesture = trade ? "pass" : shift.task == .wait ? "stand" : solo ? "work" : "greet"
        until(greeting + (solo ? 110 : 60), gesture, back: keeper)
        if keeper {
            if departure - middle > 255 { until(middle+174, "idle", back: true) }
            until(departure, shift.task == .wait ? "idle" : "work", back: true)
        } else {
            until(departure - 30, "stand")
            until(departure, "turn")
        }
        until(departure + travel, "walk", back: true)
        until(shift.end, "outside")
        return result!
    }
}
