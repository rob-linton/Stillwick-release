import Foundation

/// Choose one obligation at a time. Alternate distant calls when both
/// streets are present. A shorter path home gives the shop a busier day.
struct Errand: Codable, Equatable {
    static let pickupWait = 64...128
    private(set) var visit, smith: Visit
    let bridge: Bool
    let waiting, water, lookout, counter, pickup: Int
    let overnight: Int?
    let seed: UInt64

    init(number: Int, previous: Visit, available: District, seed: UInt64,
         habits: WorkshopHabits? = nil, overnight: Int? = nil) {
        self.overnight = overnight
        var draw = VillageRandom(seed: seed)
        let wings = available.visible.filter { $0 != .market }
        let next = wings.filter { $0 != previous }
        if wings.count == 2 {
            // Cover both sides on this round. Swap jobs on the next.
            visit = next[draw.choose(next.count)]
        } else if let wing = wings.first,
                  number == 0 || previous == .market || available.contains(.marketHidden) || draw.choose(3) != 0 {
            visit = wing
        } else {
            visit = .market
        }
        smith = wings.first { [visit] in $0 != visit } ?? wings.first ?? .market
        let scenic = number == 0 || (number % 3 != 1 && draw.choose(5) != 0)
        bridge = scenic || habits?.detour == true
        // Work strokes end on whole 90-tick boundaries. Let the smith
        // finish the interrupted job before reaching for the bread.
        let strokes = number == 0 ? 0 : draw.choose(4)
        waiting = max(0, strokes - (habits?.expectingDelivery == true ? 1 : 0)) * 90
        water = 140 + draw.choose(240)
        lookout = 238 + draw.choose(235)
        counter = 83 + draw.choose(200)
        pickup = Self.pickupWait.lowerBound + draw.choose(Self.pickupWait.count)
        self.seed = draw.seed
    }

    /// Reroute before leaving the forge. Once a crossing starts we finish
    /// it, even off camera, instead of teleporting the walker between doors.
    mutating func redirect(_ streets: District, phase: Int) {
        let plan = Schedule(self)
        let wings = streets.visible.filter { $0 != .market }
        if phase < plan.departure {
            if !wings.contains(visit) && (visit != .market || smith == .market || wings.count == 2 ||
                                         streets.contains(.marketHidden)) {
                visit = wings.first ?? .market
            }
            smith = wings.first { $0 != visit } ?? wings.first ?? .market
        } else if visit == .east, phase < plan.smithDeparture {
            // The apprentice has the quay first. Her crossing leaves time
            // to cancel or restore the smith's trip before he starts out.
            smith = wings.contains(.east) ? .east : .market
        } else if phase < plan.counterTurn && visit != .east {
            if visit == .west && !wings.contains(.west) { visit = .market }
            if wings.contains(.west), smith != .west || streets.contains(.marketHidden) {
                visit = .west
            }
        }
    }

    var valid: Bool {
        (0...270).contains(waiting) && waiting % 90 == 0 && (140..<380).contains(water)
            && (238..<473).contains(lookout) && (83..<283).contains(counter) && Self.pickupWait.contains(pickup)
    }
}

struct Schedule {
    static let reach = 60
    let spans: [ActivitySpan]
    let offer, take, refill, end: Int
    let departure, counterTurn, smithDeparture: Int
    let smithAway: Range<Int>
    init(_ job: Errand) {
        var time = job.overnight ?? 0
        var plan = [ActivitySpan]()
        func play(_ action: Activity, _ frames: Range<Int>, for length: Int? = nil) {
            let duration = length ?? frames.count
            plan.append(ActivitySpan(action: action, begin: time, length: duration, source: frames))
            time += duration
        }
        func outing(_ action: Activity) {
            let count = Int((StreetTimes.duration(to: job.visit.panel) * 60).rounded())
            play(action, 0..<count)
        }
        play(.deliver, 0..<510)
        play(.waitAtForge, 510..<530, for: 20 + job.waiting)
        play(.offer, 530..<582)
        offer = time
        take = time + job.pickup + Self.reach
        play(.thank, 582..<664, for: job.pickup + 150)
        departure = time
        if job.visit == .east { outing(.east) }
        // The narrow hydrangea walk only has room for one pedestrian.
        // Keep the decision boundary even when the quay is temporarily
        // hidden. A western trip starts immediately on its separate path.
        smithDeparture = job.visit == .east && job.smith != .west ? time : departure
        let start = smithDeparture + 90
        let duration = Int(StreetTimes.smith(to: job.smith.panel)) * VillageClock.rate
        smithAway = start..<(start + duration)
        play(.returnToRiver, 664..<1306)
        play(.watchWater, 1306..<1492, for: job.water)
        if job.bridge {
            play(.climb, 1492..<2356)
            play(.observe, 2356..<2673, for: job.lookout)
            play(.descend, 2673..<3900)
        } else {
            play(.shortcut, 3390..<3900)
        }
        counterTurn = time
        if job.visit == .west { outing(.west) }
        play(.visitCounter, 3900..<3969, for: job.counter)
        play(.collect, 3969..<4021)
        refill = time
        play(.leave, 4021..<4442)
        end = time
        spans = plan
    }

    func activity(at tick: Int) -> ActivitySpan {
        spans.first { $0.end > tick } ?? spans[spans.count - 1]
    }
}
