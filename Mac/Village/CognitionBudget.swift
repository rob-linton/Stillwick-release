import Foundation

/// AC-only experiment. Wall time, not watts. One slot lasts 15 real seconds.
/// Finish ahead of the next revision even if the first renewal arrived late.
enum CognitionBudget {
    static let minuteAllowance: TimeInterval = 42
    static let minimumWindow: TimeInterval = 6
    static let maximumWindow: TimeInterval = 12

    static func reflectionWindow(tick: Int, remaining: TimeInterval) -> TimeInterval? {
        let ticks = NeighbourShift.midpoint - tick % NeighbourShift.midpoint
        let room = Double(ticks) / Double(VillageClock.rate) - 1.5
        let window = min(maximumWindow, room, remaining)
        return window >= minimumWindow ? window : nil
    }

    /// Generation is bounded twice: by the request's time allowance and a
    /// model-specific token ceiling. Leave room for prompt and closed choices.
    static func tokens(size: Int, seconds: Double, reflective: Bool, night: Bool, previousRate: Int = 0) -> Int {
        if !reflective { return size == 14 ? 30 : 48 }
        let limit = night ? 128 : 96
        let estimate = size == 14 ? 13.0 : 23.0
        let throughput = previousRate > 0 ? 0.95 * Double(previousRate) / 10 : estimate
        return min(limit, max(30, Int((seconds - 3.5) * throughput)))
    }
}
