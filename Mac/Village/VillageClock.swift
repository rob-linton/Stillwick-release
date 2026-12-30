import Foundation

/// A tick is a unit of saved choreography. No 60 Hz timer is involved.
/// One sample feeds every activity, even if multiple displays are active.
struct VillageClock {
    static let rate = 60
    private var origin: TimeInterval?
    private var fraction = 0.0
    var living: Bool { origin != nil }

    mutating func start(_ now: TimeInterval) {
        if origin == nil && now.isFinite { origin = now }
    }

    mutating func sample(_ now: TimeInterval) -> Int {
        guard let previous = origin, now.isFinite, now > previous else { return 0 }
        origin = now
        let delta = now - previous
        // Active presenters renew at half-second intervals. Don't simulate
        // a missing session after a suspend or long scheduling gap.
        guard delta <= 2 else { return 0 }
        fraction += delta * Double(Self.rate)
        let ticks = Int(fraction.rounded(.down))
        fraction -= Double(ticks)
        return ticks
    }

    mutating func pause(_ now: TimeInterval) -> Int {
        let ticks = sample(now)
        origin = nil
        // Snapshots carry whole ticks. Resume at the same boundary as a
        // fresh projection, even if a pickup is less than a tick away.
        fraction = 0
        return ticks
    }
}

struct VillageDate: Equatable {
    let day, hour, minute: Int
    init(ticks: Int) {
        let minutes = ticks / 30 + 6 * 60
        day = minutes / 1440 + 1
        hour = minutes / 60 % 24
        minute = minutes % 60
    }
}
