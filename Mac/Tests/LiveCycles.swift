import AppKit
import ScreenSaver
import AVFoundation

/// A second AppKit process exercises the actual saver bundle. These windows
/// are never ordered on screen. No system input or preferences are changed.
extension LivePlayback {
    private final class CycleView {
        let window: RemoteWindow
        let saver: ScreenSaverView
        let video: AVPlayerLayer
        var panel: StreetPanel

        @MainActor init(_ type: ScreenSaverView.Type, _ screen: NSScreen, preview: Bool) throws {
            let rect = CGRect(origin: .zero, size: screen.frame.size)
            window = RemoteWindow(contentRect: rect, styleMask: .borderless, backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            guard let host = type.init(frame: rect, isPreview: preview), let scene = host.subviews.first else {
                throw Failure("Missing saver view")
            }
            saver = host
            panel = StreetPanel.panel(for: screen)
            window.contentView = saver
            saver.layoutSubtreeIfNeeded()
            video = try LivePlayback.videoLayer(in: scene)
        }

        @MainActor func stop() throws {
            let old = video.player as? AVQueuePlayer
            saver.stopAnimation()
            saver.stopAnimation()
            saver.animateOneFrame()
            if let old { try LivePlayback.stopped(video, old) }
            guard video.player == nil,
                  !(video.superlayer?.sublayers ?? []).contains(where: { $0.name?.hasPrefix("Stillwick.") == true })
            else { throw Failure("Dismissed view retained active playback or sprites") }
        }

        @MainActor func start() {
            saver.startAnimation()
            saver.startAnimation()
            saver.animateOneFrame()
        }

        @MainActor func ready() -> Bool {
            guard let queue = video.player, let asset = queue.currentItem?.asset as? AVURLAsset,
                  queue.rate > 0, queue.isMuted, !queue.preventsDisplaySleepDuringVideoPlayback,
                  asset.url.lastPathComponent == panel.rawValue + ".mp4",
                  video.isReadyForDisplay, video.frame.contains(saver.bounds),
                  queue.currentTime().seconds > 0.1 else { return false }
            if panel != .market { return true }
            let roots = Set((video.superlayer?.sublayers ?? []).compactMap(\.name))
            return roots.isSuperset(of: ["Stillwick.MarketWalk","Stillwick.Calico","Stillwick.Smith"])
        }
    }

    private static func waitForCycle(_ views: [CycleView]) async throws {
        for i in 0..<120 {
            if i % 9 == 0 {
                for view in views { view.saver.animateOneFrame() }
                guard PowerPolicy.permitsMotion, LiveResources().rss < 2300 else {
                    throw Failure("Stopped at the power or memory guard")
                }
            }
            if views.allSatisfy({ $0.ready() }) { return }
            try await Task.sleep(for: .milliseconds(50))
        }
        throw Failure("Cycle startup failed. Check input, panel roles and queue progress.")
    }

    static func testCycles() async throws {
        guard let bundle = Bundle(path: CommandLine.arguments[1]), bundle.load(),
              let saver = bundle.principalClass as? ScreenSaverView.Type,
              let id = bundle.bundleIdentifier, let defaults = ScreenSaverDefaults(forModuleWithName: id),
              !defaults.bool(forKey: "sound") else { throw Failure("Need a silent test host") }
        let screens = StreetPanel.screens
        let views = try screens.map { try CycleView(saver,$0,preview:false) }
        let preview = try CycleView(saver,screens[0],preview:true)
        defer {
            for view in views + [preview] {
                view.saver.stopAnimation()
                view.window.contentView = nil
                view.window.close()
            }
        }

        // Dismiss during startup, after queue creation and in mid-decode.
        for ms in [20,305,455,690] {
            views.forEach { $0.start() }
            try await Task.sleep(for: .milliseconds(ms))
            for view in views { try view.stop() }
        }

        var first = 0.0, peak = 0.0, peakRest = 0.0
        let start = CACurrentMediaTime()
        for cycle in 1...100 {
            preview.start()
            let order = cycle.isMultiple(of: 2) ? views : Array(views.reversed())
            order.first!.start()
            try await Task.sleep(for: .milliseconds(36))
            for view in order.dropFirst() { view.start() }
            try await waitForCycle(views)
            // Mimic a primary switch while both windows remain attached.
            if cycle.isMultiple(of: 20) && views.count > 1 && Set(screens.map(\.frame.size)).count == views.count {
                let sizes = Array(views.map { $0.saver.bounds.size }.reversed())
                let panels = Array(views.map(\.panel).reversed())
                NotificationCenter.default.post(name: NSApplication.didChangeScreenParametersNotification, object: nil)
                for (i,view) in views.enumerated() {
                    view.panel = panels[i]
                    view.window.setContentSize(sizes[i])
                    view.saver.setFrameSize(sizes[i])
                    view.saver.layoutSubtreeIfNeeded()
                    view.saver.animateOneFrame()
                }
                try await waitForCycle(views)
            }
            let before = views.map { $0.video.player!.currentTime().seconds }
            try await Task.sleep(for: .milliseconds(150))
            guard zip(views,before).allSatisfy({ view,t in
                guard let after = view.video.player?.currentTime().seconds else { return false }
                return after > t || after < 0.25 && t > 44
            }), preview.video.player == nil else { throw Failure("Movie stalled or preview played") }
            peak = max(peak, LiveResources().rss)
            try preview.stop()
            try order.first!.stop()
            try await Task.sleep(for: .milliseconds(30))
            for view in order.dropFirst() { try view.stop() }
            try await Task.sleep(for: .milliseconds(380))
            let rest = LiveResources().rss
            if cycle == 1 { first = rest }
            peakRest = max(peakRest,rest)
            if cycle == 1 || cycle.isMultiple(of: 10) {
                print(String(format: "Cycle %d • %.1fs • active peak %.1f MiB • detached %.1f MiB • detached peak %.1f MiB",
                             cycle,CACurrentMediaTime()-start,peak,rest,peakRest))
                fflush(stdout)
            }
            guard rest < 600, peak < 2300 else { throw Failure("Unexpected resident memory after dismissal") }
        }
        try await Task.sleep(for: .seconds(2))
        guard LiveResources().rss < first + 100 else { throw Failure("Sustained detached memory growth") }
        print("100 two-stage launches, previews, late callbacks and dismissals passed on",views.count,"simulated panels")
    }
}
