import AppKit

@MainActor
final class DesktopController: NSObject {
    var enabled = false {
        didSet {
            guard enabled != oldValue else { return }
            if enabled {
                show()
            } else {
                removeWindows()
                summary = "Desktop off"
            }
        }
    }
    var soundEnabled = false {
        didSet {
            if playing && oldValue != soundEnabled { evaluate() }
        }
    }
    private(set) var summary = "Desktop off"

    private let events = DesktopEvents()
    // All panels share the same policy and timer.
    private var windows: [DesktopWindow] = []
    private var timer: Timer?
    private var playing: Bool { windows.contains { $0.isPlaying } }
    private var previewUntil: TimeInterval = 0
    private var idleSince = ProcessInfo.processInfo.systemUptime

    override init() {
        super.init()
        events.changed = { [weak self] rebuild, resetIdle in
            guard let self, self.enabled else { return }
            if resetIdle {
                self.idleSince = ProcessInfo.processInfo.systemUptime
                self.previewUntil = 0
            }
            if rebuild {
                self.removeWindows()
                self.show()
            } else {
                self.evaluate()
            }
        }
    }

    func preview() {
        enabled = true
        previewUntil = ProcessInfo.processInfo.systemUptime + DesktopPolicy.previewLength
        evaluate()
    }

    /// Terminal shutdown. Toggle enabled for an ordinary on/off cycle.
    func stop() {
        events.stop()
        enabled = false
    }

    private func show() {
        for screen in StreetPanel.screens {
            guard let window = DesktopWindow.make(on: screen) else { break }
            windows.append(window)
        }
        guard !windows.isEmpty else {
            summary = "Desktop unavailable"
            return
        }
        for window in windows { window.orderFrontRegardless() }
        evaluate()
    }

    private func removeWindows() {
        timer?.invalidate()
        timer = nil
        previewUntil = 0
        for window in windows {
            window.scene.stop()
            window.close()
        }
        windows.removeAll()
    }

    private func evaluate() {
        timer?.invalidate()
        timer = nil
        guard enabled, !windows.isEmpty else { return }

        let now = ProcessInfo.processInfo.systemUptime
        let visible = windows.filter { $0.isVisible && $0.occlusionState.contains(.visible) }
        let finder = NSWorkspace.shared.frontmostApplication?.bundleIdentifier == "com.apple.finder"
        let preview = now < previewUntil
        let available = events.awake && !VillageSession.shared.runtime.reserved
        let candidate = available && !visible.isEmpty && (finder || preview)
        let age = candidate && !preview ? InputAge.seconds : 0
        let decision = DesktopPolicy.decide(
            awake: available, visible: !visible.isEmpty, finderActive: finder, preview: preview,
            limit: candidate ? PowerPolicy.limit : nil, observesPower: events.observesPower,
            idleSeconds: min(age, now - idleSince)
        )

        switch decision {
        case .suspended: summary = "Resting · session inactive"
        case .covered: summary = "Resting · desktop covered"
        case .working: summary = "Resting · switch to Finder"
        case .powerLimited:
            previewUntil = 0
            summary = "Resting · power or motion settings"
        case .waiting: summary = "Resting · waiting for idle"
        case .playing: summary = "Village awake"
        case .previewing: summary = "Previewing for 30 seconds"
        }

        // A covered panel can rejoin a visible trial. Covering all ends it.
        if !decision.runsMovie && (playing || decision == .suspended) { previewUntil = 0 }
        for window in windows {
            window.setPlayback(active: decision.runsMovie && visible.contains(window),
                               sound: soundEnabled)
        }
        if let delay = decision.nextCheck { schedule(after: delay) }
    }

    private func schedule(after delay: TimeInterval) {
        let check = Timer(timeInterval: delay, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated { self?.evaluate() }
        }
        check.tolerance = min(delay / 10, 1)
        RunLoop.main.add(check, forMode: .common)
        timer = check
    }
}
