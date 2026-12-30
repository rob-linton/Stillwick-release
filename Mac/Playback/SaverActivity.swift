import Foundation

/// loginwindow can start a hot-corner or idle saver without starting
/// ScreenSaverEngine.app. The companion sees the start before macOS loads
/// either remote view. A lock screen alone never opens this interval.
@MainActor
struct SaverActivity {
    private var began: TimeInterval?
    private var confirmed: TimeInterval?

    mutating func start(at now: TimeInterval) {
        began = now
        confirmed = nil
    }

    mutating func end() {
        began = nil
        confirmed = nil
    }

    mutating func permits(at now: TimeInterval, idle: TimeInterval) -> Bool {
        guard let began, now >= began else { return false }
        // A cold load can take several seconds. After the initial request,
        // allow a display to rejoin only near a recent living projection.
        if let confirmed {
            guard now >= confirmed, now - confirmed <= 3 else { return false }
        } else {
            guard now - began <= 12 else { return false }
        }
        // Ignore only the tail of the gesture that opened the corner.
        // New input also vetoes a lease if a stop notification was lost.
        guard InputAge.permitsSaver(elapsed: max(0, now - began - 0.5), idle: idle) else { return false }
        confirmed = now
        return true
    }
}
