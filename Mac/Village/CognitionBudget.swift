import Foundation

/// AC-only experiment. Wall time, not watts. One slot lasts 15 real seconds.
/// Finish ahead of the next revision even if the first renewal arrived late.
enum CognitionBudget {
    static let minimumWindow: TimeInterval = 6
    static let maximumWindow: TimeInterval = 12.5

    /// Leave time for the owner sample and the full two-second clock
    /// tolerance of the other process before the roster can change.
    static func canPublish(at tick: Int) -> Bool {
        NeighbourShift.midpoint - tick % NeighbourShift.midpoint > 2 * VillageClock.rate
    }

    static func reflectionWindow(tick: Int, remaining: TimeInterval, warmRate: Int = 0) -> TimeInterval? {
        let ticks = NeighbourShift.midpoint - tick % NeighbourShift.midpoint
        let room = Double(ticks) / Double(VillageClock.rate) - 2.5
        let window = min(maximumWindow, room, remaining)
        // A fast warm decoder can finish a short second opinion in the
        // tail of a slot. Never shorten the projection or power margin.
        let minimum = warmRate >= 160 ? 4.5 : minimumWindow
        return window >= minimum ? window : nil
    }

    /// Generation is bounded twice: by the request's time allowance and a
    /// model-specific token ceiling. Leave room for prompt and closed choices.
    static func tokens(size: Int, seconds: Double, reflective: Bool, night: Bool, previousRate: Int = 0) -> Int {
        if !reflective { return size == 14 ? 30 : 48 }
        let limit = night ? 128 : 124
        let estimate = size == 14 ? 13.0 : 23.0
        let throughput = previousRate > 0 ? 0.95 * Double(previousRate) / 10 : estimate
        return min(limit, max(30, Int((seconds - 2.5) * throughput)))
    }
}
