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
    var animateWhileWorking = false {
        didSet {
            guard oldValue != animateWhileWorking else { return }
            trial = .init()
            if enabled { evaluate() }
        }
    }
    private(set) var summary = "Desktop off"

    private let events = DesktopEvents()
    // All panels share the same policy and timer.
    private var windows: [DesktopWindow] = []
    private var timer: Timer?
    private var playing: Bool { windows.contains { $0.isPlaying } }
    private var trial = DesktopPolicy.Preview()
    private var idleSince = ProcessInfo.processInfo.systemUptime
    private var recovery = DesktopPolicy.Recovery()

    override init() {
        super.init()
        // The menu owns the saver even when the desktop switch is off.
        events.fullSaverChanged = { VillageSession.shared.runtime.fullSaverChanged($0) }
        events.changed = { [weak self] rebuild, resetIdle in
            guard let self, self.enabled else { return }
            if resetIdle {
                self.idleSince = ProcessInfo.processInfo.systemUptime
                self.trial = .init()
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
        let opening = !enabled
        enabled = true
        guard !windows.isEmpty else { return }
        trial.request(at: ProcessInfo.processInfo.systemUptime, opening: opening)
        evaluate(retry: true)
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
        trial = .init()
        VillageSession.shared.settle(removing: windows.map(\.scene))
        for window in windows { window.close() }
        windows.removeAll()
    }

    private func evaluate(retry: Bool = false) {
        timer?.invalidate()
        timer = nil
        guard enabled, !windows.isEmpty else { return }

        let now = ProcessInfo.processInfo.systemUptime
        let visible = windows.filter { $0.isVisible && $0.occlusionState.contains(.visible) }
        let finder = !animateWhileWorking && NSWorkspace.shared.frontmostApplication?.bundleIdentifier == "com.apple.finder"
        let available = events.awake && !VillageSession.shared.runtime.reserved
        // An existing event can report pressure even while Finder is in
        // the background. Fully covered desktops still get no timer.
        let limit = available ? PowerPolicy.limit : nil
        let remaining = available ? recovery.observe(limit, at: now) : 0
        let preview = trial.active(at: now, allowed: available && limit == nil && remaining <= 0,
                                   visible: !visible.isEmpty)
        let automatic = available && !visible.isEmpty && finder && !preview
        let age = automatic ? InputAge.seconds : 0
        let decision = DesktopPolicy.decide(
            awake: available, visible: !visible.isEmpty, finderActive: finder, preview: preview,
            limit: limit, observesPower: events.observesPower,
            idleSeconds: min(age, now - idleSince), recoveryRemaining: remaining,
            animateWhileWorking: animateWhileWorking
        )

        switch decision {
        case .suspended: summary = "Resting · session inactive"
        case .covered: summary = "Resting · desktop covered"
        case .working: summary = "Resting · switch to Finder"
        case .powerLimited: summary = "Resting · power or motion settings"
        case .waiting: summary = remaining > 0 ? "Resting · recovering" : "Resting · waiting for idle"
        case .playing: summary = "Village awake"
        case .previewing: summary = "Previewing for 30 seconds"
        }

        let participating = VillageSession.shared.runtime.reserved ? [] : visible
        DesktopWindow.apply(windows, visible: participating, active: decision.runsMovie,
                            sound: soundEnabled, retry: retry)
        // No more 500 ms checks when the last decoder has fallen back.
        if decision.runsMovie && !playing {
            trial = .init()
            summary = "Resting · media unavailable"
            return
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
