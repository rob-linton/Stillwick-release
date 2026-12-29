import Foundation

/// One deadline per peer, shared by all its active displays. Moving the
/// pending fire date on confirmation requires no independent polling.
@MainActor
final class SceneDeadline {
    private(set) var last = 0.0
    private var timer: Timer?
    private let expire: () -> Void

    init(expire: @escaping () -> Void) { self.expire = expire }

    func accepts(_ time: TimeInterval) -> Bool {
        timer != nil && time >= last && time < last + SceneEnvelope.lifetime
    }

    func arm(_ time: TimeInterval) {
        last = time
        let delay = max(0, time + SceneEnvelope.lifetime - ProcessInfo.processInfo.systemUptime)
        if let timer {
            timer.fireDate = Date(timeIntervalSinceNow: delay)
            return
        }
        let next = Timer(timeInterval: delay, repeats: false) { [weak self] fired in
            MainActor.assumeIsolated {
                guard let self, self.timer === fired else { return }
                self.expire()
            }
        }
        timer = next
        RunLoop.main.add(next, forMode: .common)
    }

    func cancel() {
        timer?.invalidate()
        timer = nil
    }

    deinit { timer?.invalidate() }
}
