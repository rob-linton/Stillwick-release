import Foundation

/// Choose one obligation at a time. Alternate distant calls when both
/// streets are present. A shorter path home gives the shop a busier day.
struct Errand: Codable, Equatable {
    let visit: Visit
    let bridge: Bool
    let waiting, water, lookout, counter, pickup: Int
    let seed: UInt64

    init(number: Int, previous: Visit, available: District, seed: UInt64) {
        var draw = VillageRandom(seed: seed)
        var choices: [Visit] = []
        if available.contains(.east) { choices.append(.east) }
        if available.contains(.west) { choices.append(.west) }
        if choices.count > 1 { choices.removeAll { $0 == previous } }
        // First trip shows the handoff and a neighbouring street. Leave
        // gaps between subsequent visits to give the market time to breathe.
        if !choices.isEmpty && (number == 0 || (previous == .market && draw.choose(4) != 0)) {
            visit = choices[draw.choose(choices.count)]
        } else {
            visit = .market
        }
        bridge = number == 0 || (number % 3 != 1 && draw.choose(5) != 0)
        // Work strokes end on whole 90-tick boundaries. Let the smith
        // finish the interrupted job before reaching for the bread.
        waiting = (number == 0 ? 0 : draw.choose(4)) * 90
        water = 140 + draw.choose(240)
        lookout = 238 + draw.choose(235)
        counter = 83 + draw.choose(200)
        pickup = 64 + draw.choose(65)
        self.seed = draw.seed
    }

    var valid: Bool {
        (0...270).contains(waiting) && waiting % 90 == 0 && (140..<380).contains(water)
            && (238..<473).contains(lookout) && (83..<283).contains(counter) && (64..<129).contains(pickup)
    }
}

struct Schedule {
    let spans: [ActivitySpan]
    let offer, take, refill, end: Int
    init(_ job: Errand) {
        var time = 0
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
        take = time + job.pickup + 60
        play(.thank, 582..<664, for: job.pickup + 150)
        if job.visit == .east { outing(.east) }
        play(.returnToRiver, 664..<1306)
        play(.watchWater, 1306..<1492, for: job.water)
        if job.bridge {
            play(.climb, 1492..<2356)
            play(.observe, 2356..<2673, for: job.lookout)
            play(.descend, 2673..<3900)
        } else {
            play(.shortcut, 3426..<3900)
        }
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
