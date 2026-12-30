import Foundation

/// macOS orders and dismisses the two full-screen windows in separate
/// callbacks. Sample the final set once per burst, never after the last stop.
@MainActor
final class PanelBatch {
    private let schedule: (Timer) -> Void
    private var timer: Timer?
    var pending: Bool { timer != nil }

    // Keep timer creation and cancellation here. Tests can control delivery
    // without running the display host or racing its real-time deadline.
    init(schedule: @escaping (Timer) -> Void = { RunLoop.main.add($0, forMode: .common) }) {
        self.schedule = schedule
    }

    func collect(_ apply: @escaping @MainActor () -> Void) {
        guard !pending else { return }
        // The deadline is anchored to the first change. Repeated layout
        // notifications cannot postpone presentation indefinitely.
        let next = Timer(timeInterval: 0.12, repeats: false) { [weak self] fired in
            MainActor.assumeIsolated {
                guard let self, self.timer === fired else { return }
                self.timer = nil
                apply()
            }
        }
        timer = next
        schedule(next)
    }

    func cancel() {
        timer?.invalidate()
        timer = nil
    }
}
