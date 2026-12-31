import Foundation

/// The normal power, idle and pressure checks remain hard stops. Shape the
/// remaining work within an eligible session using load and actual response
/// time. No timer or hardware query is needed inside the renderer.
struct PlanningHeadroom {
    private var nextSample = -Double.infinity
    private(set) var allowance: Double = 0

    mutating func sample(at time: Double, load: @autoclosure () -> Double) {
        guard time >= nextSample else { return }
        nextSample = time + 2
        allowance = Self.seconds(load: load())
    }

    /// Serial tasks leave a rolling window no faster than new work
    /// enters it. Find the longest safe prefix to within a few milliseconds.
    func room(upTo offered: Double, at start: Double, occupied: (Double) -> Double) -> Double {
        guard offered.isFinite, offered > 0, allowance > 0 else { return 0 }
        func fits(_ duration: Double) -> Bool {
            duration + occupied(start + duration) <= allowance
        }
        if fits(offered) { return offered }
        var low = 0.0, high = offered
        for _ in 0..<14 {
            let mid = (low + high) / 2
            if fits(mid) { low = mid } else { high = mid }
        }
        return low
    }

    static func seconds(load: Double) -> Double {
        guard load.isFinite, load >= 0, load < 0.85 else { return 0 }
        // Max 85% of the minute. Reduce the planner's claim as the Mac
        // becomes busy, leaving room for booked decisions at high loads.
        return 51 - 31 * max(0, (load - 0.52) / 0.33)
    }
}
