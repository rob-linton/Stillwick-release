import AppKit

@MainActor
final class DesktopController: NSObject {
    var enabled = false {
        didSet {
            guard enabled != oldValue else { return }
            if enabled {
                show()
            } else {
                removeWindow()
                summary = "Desktop off"
            }
        }
    }
    var soundEnabled = false {
        didSet {
            if playing && oldValue != soundEnabled { evaluate(refreshSound: true) }
        }
    }
    private(set) var summary = "Desktop off"

    private let events = DesktopEvents()
    private var window: DesktopWindow?
    private var timer: Timer?
    private var playing = false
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
                self.removeWindow()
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
        guard let screen = NSScreen.screens.first,
              let desktop = DesktopWindow.make(on: screen) else {
            summary = "Desktop unavailable"
            return
        }
        window = desktop
        desktop.orderFrontRegardless()
        evaluate()
    }

    private func removeWindow() {
        timer?.invalidate()
        timer = nil
        playing = false
        previewUntil = 0
        window?.scene.stop()
        window?.close()
        window = nil
    }

    private func evaluate(refreshSound: Bool = false) {
        timer?.invalidate()
        timer = nil
        guard enabled, let window else { return }

        let now = ProcessInfo.processInfo.systemUptime
        let visible = window.isVisible && window.occlusionState.contains(.visible)
        let finder = NSWorkspace.shared.frontmostApplication?.bundleIdentifier == "com.apple.finder"
        let preview = now < previewUntil
        let candidate = events.awake && visible && (finder || preview)
        let age = candidate && !preview ? InputAge.seconds : 0
        let decision = DesktopPolicy.decide(
            awake: events.awake, visible: visible, finderActive: finder, preview: preview,
            powerOK: candidate && PowerPolicy.permitsMotion,
            idleSeconds: min(age, now - idleSince)
        )

        switch decision {
        case .suspended: summary = "Resting · session inactive"
        case .covered: summary = "Resting · desktop covered"
        case .working: summary = "Resting · switch to Finder"
        case .powerLimited: summary = "Resting · power or motion settings"
        case .waiting: summary = "Resting · waiting for idle"
        case .playing: summary = "Village awake"
        case .previewing: summary = "Previewing for 30 seconds"
        }

        if decision.runsMovie {
            if !playing || refreshSound { window.scene.play(sound: soundEnabled) }
        } else {
            // Do not revive a playing trial after it was hidden or suspended.
            if playing || decision == .powerLimited || decision == .suspended { previewUntil = 0 }
            if playing { window.scene.pause() }
        }
        playing = decision.runsMovie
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
