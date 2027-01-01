import AppKit
import ScreenSaver
import OSLog

/// Each display owns a panel. Only the market carries sound.
@MainActor
@objc(StillwickSaverView)
final class StillwickSaverView: ScreenSaverView {
    private static let owners = NSMapTable<NSString, StillwickSaverView>.strongToWeakObjects()
    private static var trace = FeedTrace()
    private static weak var inkOwner: StillwickSaverView?
    private static let log = Logger(subsystem: "com.rob-linton.stillwick.saver", category: "Playback")
    private var host = SaverHost()
    private lazy var options = SaverOptions()
    override var hasConfigureSheet: Bool { true }
    override var configureSheet: NSWindow? { options.sheet }
    private let scene = SkygardenView(frame: .zero)
    private let scroll = VillageScroll()
    private var feed: FeedLayer?
    private var fallback = SaverOverlays()
    private var reportedEntry = false
    private var reportedTiming = false
    private var previewOnly = true
    private var startedAt: TimeInterval?
    private var startup: Task<Void, Never>?
    private var expiry: Timer?
    private var presenting = false
    private var assignedSize: CGSize?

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
        // The host renews playback permission. AVFoundation supplies frames.
        animationTimeInterval = previewOnly ? 60 : 0.5
        scene.playbackFailed = { [weak self] in self?.stopAnimation() }
        scene.frame = bounds
        scene.autoresizingMask = [.width, .height]
        addSubview(scene)
    }

    override func startAnimation() {
        guard startedAt == nil else { return }
        startedAt = ProcessInfo.processInfo.systemUptime
        super.startAnimation()
        guard !previewOnly else { return }
        // Pin this launch before the window-ordering delay. A dropped
        // lock-screen callback cannot join a later full-screen session.
        guard host.admit() else {
            Self.log.notice("No full saver at remote start")
            stopAnimation()
            return
        }
        observeSuspension()
        // A repeat launch can briefly report visibility on the old remote
        // context. Let AppKit finish ordering the window before attaching video.
        // Host frame callbacks need not begin during this transition.
        Self.log.notice("Preparing \(Int(self.bounds.width))x\(Int(self.bounds.height)) remote=\(SaverHost.remote)")
        startup = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(250))
            guard !Task.isCancelled, let self else { return }
            self.startup = nil
            self.renewPlayback()
        }
    }

    override func animateOneFrame() {
        guard startedAt != nil, !previewOnly, startup == nil else { return }
        renewPlayback()
    }

    private func renewPlayback() {
        guard let start = startedAt else { return }
        let elapsed = ProcessInfo.processInfo.systemUptime - start
        // A manually invoked saver can begin immediately after a click.
        // Later activity also ends playback if the host misses its stop.
        guard InputAge.permitsSaver(elapsed: elapsed, idle: InputAge.seconds) else {
            Self.log.notice("Stopped for input")
            stopAnimation()
            return
        }
        guard host.admit() else {
            Self.log.notice("No active full saver for remote view")
            stopAnimation()
            return
        }
        // The service window lives in a different process from the display.
        // Its local occlusion flag can be false throughout a full-screen run.
        // Require attachment and live host callbacks, including on repeat runs.
        guard let window, !bounds.isEmpty,
              SaverHost.remote || (window.isVisible && !isHiddenOrHasHiddenAncestor &&
                                  window.occlusionState.contains(.visible)) else {
            // Allow a brief interval for the host to order the window on screen.
            if presenting || elapsed > 2 {
                Self.log.notice("Stopped for window visibility attached=\(self.window != nil) empty=\(self.bounds.isEmpty)")
                stopAnimation()
            }
            return
        }
        if !presenting || assignedSize != bounds.size {
            let screens = StreetPanel.screens
            let occupied = Set(StreetPanel.allCases.filter {
                guard let owner = Self.owners.object(forKey: $0.rawValue as NSString) else { return false }
                return owner !== self
            })
            guard let panel = StreetPanel.saverPanel(
                size: bounds.size, frames: screens.map(\.frame),
                reported: window.screen.flatMap { screens.firstIndex(of: $0) }, occupied: occupied
            ) else {
                if presenting { stopAnimation() }
                return
            }
            if presenting && panel != scene.panel { releasePanel() }
            assignedSize = bounds.size
            scene.frame = bounds
            scene.layoutSubtreeIfNeeded()
            scene.show(panel)
        }
        if let reason = PowerPolicy.reason {
            Self.log.notice("Stopped for power policy \(reason, privacy: .public)")
            stopAnimation()
            return
        }
        if !presenting {
            // A reused host may retain the previous view after dismissal.
            let name = scene.panel.rawValue
            Self.owners.object(forKey: name as NSString)?.stopAnimation()
            Self.owners.setObject(self, forKey: name as NSString)
            presenting = true
            let audible = scene.panel == .market && SaverOptions.playSounds
            fallback = SaverOverlays(journal: SaverOptions.showJournal, everyDisplay: SaverOptions.everyDisplay)
            feed = FeedLayer()
            let visible = window.occlusionState.contains(.visible)
            Self.log.notice("Start \(name, privacy: .public) \(Int(self.bounds.width))x\(Int(self.bounds.height)) sound=\(audible) localVisible=\(visible)")
            scene.play(sound: audible)
        }
        if expiry == nil {
            let timer = Timer(timeInterval: 2, target: self, selector: #selector(expire(_:)),
                              userInfo: nil, repeats: false)
            expiry = timer
            RunLoop.main.add(timer, forMode: .common)
        }
        if SaverHost.remote { VillageSession.shared.runtime.renew() }
        updateInk()
        expiry?.fireDate = Date(timeIntervalSinceNow: 2)
    }

    // Only a live projection or standalone movie gets the scroll and journal.
    // Use street order because the remote windows can report the same screen.
    private func updateInk() {
        guard scene.video.player != nil, VillageSession.shared.runtime.playing,
              let parent = scene.video.superlayer else {
            clearInk()
            return
        }
        let first = StreetPanel.allCases.first {
            Self.owners.object(forKey: $0.rawValue as NSString) != nil
        } == scene.panel
        let runtime = VillageSession.shared.runtime
        let settings = (runtime.saverOverlays ?? fallback).onStreet(first: first)
        if first {
            if Self.inkOwner !== self {
                Self.inkOwner?.relinquishScroll()
                Self.inkOwner = self
            }
            if settings.welcome { scroll.place(on: parent, bundle: scene.assets) }
            else { scroll.remove() }
        } else if Self.inkOwner === self {
            relinquishScroll()
        }
        if let feed, settings.journal || settings.meter {
            let state = runtime.state
            feed.update(settings.journal ? Self.trace.read(state) : [], at: state.elapsed,
                        reading: settings.meter ? runtime.reading : nil,
                        besideScroll: settings.welcome, on: parent)
            // Confirm placement once per launch without logging village history.
            if !reportedEntry, feed.hasEntry {
                reportedEntry = true
                Self.log.notice("Journal visible on \(self.scene.panel.rawValue, privacy: .public)")
            }
            if !reportedTiming, feed.hasTiming {
                reportedTiming = true
                Self.log.notice("Local AI meter visible on \(self.scene.panel.rawValue, privacy: .public)")
            }
        } else {
            feed?.remove()
        }
    }

    // Retain only the overlays requested on the other streets during a handoff.
    private func relinquishScroll() {
        Self.inkOwner = nil
        scroll.remove()
        let secondary = (VillageSession.shared.runtime.saverOverlays ?? fallback).onStreet(first: false)
        if !secondary.meter { feed?.removeMeter() }
        if !secondary.journal { feed?.removeEntries() }
    }

    private func clearInk() {
        if Self.inkOwner === self { Self.inkOwner = nil }
        scroll.remove()
        feed?.remove()
    }

    @objc private func expire(_ timer: Timer) {
        // The host stopped issuing callbacks while the movie was running.
        guard timer === expiry else { return }
        Self.log.notice("Host callbacks expired")
        stopAnimation()
    }

    override func stopAnimation() {
        guard startedAt != nil else { return }
        startedAt = nil
        host = SaverHost()
        startup?.cancel()
        startup = nil
        expiry?.invalidate()
        expiry = nil
        releasePanel()
        stopObservingSuspension()
        super.stopAnimation()
    }

    private func releasePanel() {
        let name = scene.panel.rawValue
        if Self.owners.object(forKey: name as NSString) === self {
            Self.owners.removeObject(forKey: name as NSString)
            if Self.owners.count == 0 { Self.trace = FeedTrace() }
            Self.log.notice("Stop \(name, privacy: .public)")
        }
        presenting = false
        assignedSize = nil
        clearInk()
        feed = nil
        reportedEntry = false
        reportedTiming = false
        scene.stop()
    }

    override func viewWillMove(toWindow newWindow: NSWindow?) {
        if newWindow == nil { stopAnimation() }
        super.viewWillMove(toWindow: newWindow)
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if !previewOnly, !presenting, let screen = window?.screen {
            let frames = StreetPanel.screens.map(\.frame)
            if let panel = StreetPanel.saverPanel(size: bounds.size, frames: frames,
                    reported: frames.firstIndex(of: screen.frame), occupied: []) {
                scene.show(panel)
            }
        }
    }
}

private extension StillwickSaverView {
    static var suspensionEvents: [Notification.Name] {
        [NSWorkspace.screensDidSleepNotification, NSWorkspace.willSleepNotification,
         NSWorkspace.sessionDidResignActiveNotification]
    }

    /// AppKit delivers this synchronously to all active views. Drop the old
    /// claims together so the first view to reclaim the market cannot stop
    /// its still-live neighbour during a role swap. Keep the original host
    /// generation and expiry until the next frame verifies the new layout.
    @objc func displayChanged(_ note: Notification) {
        if presenting { releasePanel() }
    }

    func observeSuspension() {
        NotificationCenter.default.addObserver(self, selector: #selector(displayChanged(_:)),
            name: NSApplication.didChangeScreenParametersNotification, object: nil)
        let center = NSWorkspace.shared.notificationCenter
        for event in Self.suspensionEvents {
            center.addObserver(self, selector: #selector(suspend(_:)), name: event, object: nil)
        }
    }

    func stopObservingSuspension() {
        NotificationCenter.default.removeObserver(self, name: NSApplication.didChangeScreenParametersNotification,
                                                   object: nil)
        let center = NSWorkspace.shared.notificationCenter
        for event in Self.suspensionEvents {
            center.removeObserver(self, name: event, object: nil)
        }
    }

    @objc func suspend(_ note: Notification) {
        stopAnimation()
    }
}
