import AppKit
import ScreenSaver

/// A self-contained, silent presenter. No desktop process is required.
@MainActor
@objc(StillwickSaverView)
final class StillwickSaverView: ScreenSaverView {
    private static weak var owner: StillwickSaverView?
    private let scene = SkygardenView(frame: .zero)
    private var previewOnly = true
    private var startedAt: TimeInterval?
    private var expiry: Timer?
    private var presenting = false

    override init?(frame: NSRect, isPreview: Bool) {
        super.init(frame: frame, isPreview: isPreview)
        previewOnly = isPreview
        installScene()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        // No explicit full-screen request. Keep the poster.
        installScene()
    }

    private func installScene() {
        // AVFoundation supplies the video frames. The host callback only
        // rechecks permission to keep the decoder active.
        animationTimeInterval = previewOnly ? 60 : 0.5
        scene.frame = bounds
        scene.autoresizingMask = [.width, .height]
        addSubview(scene)
    }

    override func startAnimation() {
        guard startedAt == nil else { return }
        startedAt = ProcessInfo.processInfo.systemUptime
        super.startAnimation()
        guard !previewOnly else { return }
        observeSuspension()
        renewPlayback()
    }

    override func animateOneFrame() {
        guard startedAt != nil, !previewOnly else { return }
        renewPlayback()
    }

    private func renewPlayback() {
        guard let start = startedAt else { return }
        let elapsed = ProcessInfo.processInfo.systemUptime - start
        // A manually invoked saver can begin immediately after a click.
        // Later activity also ends playback if the host misses its stop.
        guard InputAge.seconds + 0.15 >= elapsed else {
            stopAnimation()
            return
        }
        guard let window, window.isVisible, !isHiddenOrHasHiddenAncestor,
              window.occlusionState.contains(.visible),
              let primary = NSScreen.screens.first, window.screen == primary else {
            // Allow a brief interval for the host to order the window on screen.
            if presenting || elapsed > 2 { stopAnimation() }
            return
        }
        guard PowerPolicy.permitsMotion else {
            stopAnimation()
            return
        }
        if !presenting {
            // A reused host may retain the previous view after dismissal.
            Self.owner?.stopAnimation()
            Self.owner = self
            presenting = true
            scene.play(sound: false)
            let timer = Timer(timeInterval: 2, target: self, selector: #selector(expire(_:)),
                              userInfo: nil, repeats: false)
            expiry = timer
            RunLoop.main.add(timer, forMode: .common)
        }
        expiry?.fireDate = Date(timeIntervalSinceNow: 2)
    }

    @objc private func expire(_ timer: Timer) {
        // The host stopped issuing callbacks while the movie was running.
        guard timer === expiry else { return }
        stopAnimation()
    }

    override func stopAnimation() {
        guard startedAt != nil else { return }
        startedAt = nil
        expiry?.invalidate()
        expiry = nil
        if Self.owner === self { Self.owner = nil }
        presenting = false
        scene.stop()
        stopObservingSuspension()
        super.stopAnimation()
    }

    override func viewWillMove(toWindow newWindow: NSWindow?) {
        if newWindow == nil { stopAnimation() }
        super.viewWillMove(toWindow: newWindow)
    }
}

private extension StillwickSaverView {
    static var suspensionEvents: [Notification.Name] {
        [NSWorkspace.screensDidSleepNotification, NSWorkspace.willSleepNotification,
         NSWorkspace.sessionDidResignActiveNotification]
    }

    func observeSuspension() {
        let center = NSWorkspace.shared.notificationCenter
        for event in Self.suspensionEvents {
            center.addObserver(self, selector: #selector(suspend(_:)), name: event, object: nil)
        }
    }

    func stopObservingSuspension() {
        let center = NSWorkspace.shared.notificationCenter
        for event in Self.suspensionEvents {
            center.removeObserver(self, name: event, object: nil)
        }
    }

    @objc func suspend(_ note: Notification) {
        stopAnimation()
    }
}
