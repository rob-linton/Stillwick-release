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

        // A resumed seek can report the saved position and requested
        // rate while AVFoundation is still buffering the first frame.
        @MainActor func ready() -> Bool {
            guard let queue = video.player, let asset = queue.currentItem?.asset as? AVURLAsset,
                  queue.rate > 0, queue.timeControlStatus == .playing, queue.isMuted,
                  !queue.preventsDisplaySleepDuringVideoPlayback,
                  asset.url.lastPathComponent == panel.rawValue + ".mp4",
                  video.isReadyForDisplay, video.frame.contains(saver.bounds),
                  queue.currentTime().seconds > 0.1 else { return false }
            if panel != .market { return true }
            let roots = Set((video.superlayer?.sublayers ?? []).compactMap(\.name))
            return roots.isSuperset(of: ["Stillwick.MarketWalk","Stillwick.Calico","Stillwick.Smith"])
        }
    }

    private static func waitForCycle(_ views: [CycleView], since start: Double) async throws -> Bool {
        // A nonzero seek target can already look like a ready frame. See
        // time advance on every queue before the separate playback check.
        var previous = [ObjectIdentifier: Double]()
        var advancing = 0
        for i in 0..<120 {
            if i % 9 == 0 {
                for view in views { view.saver.animateOneFrame() }
                guard PowerPolicy.permitsMotion, LiveResources().rss < 2300 else {
                    throw Failure("Stopped at the power or memory guard")
                }
            }
            if InputAge.seconds < ProcessInfo.processInfo.systemUptime - start { return false }
            var playing = true
            for view in views {
                guard view.ready(), let player = view.video.player else { playing = false; continue }
                let position = player.currentTime().seconds
                let prior = previous.updateValue(position, forKey: ObjectIdentifier(player))
                if let prior, position > prior && position - prior < 0.25 { continue }
                playing = false
            }
            // One jump can be the seek completing. Require two successive
            // steps on both streets, within the original startup deadline.
            advancing = playing ? advancing + 1 : 0
            if advancing == 2 { return true }
            try await Task.sleep(for: .milliseconds(50))
        }
        let summary = views.map { view in
            let layer = view.video, player = layer.player
            let name = (player?.currentItem?.asset as? AVURLAsset)?.url.lastPathComponent ?? "no asset"
            return "\(view.panel.rawValue) \(name), time \(player?.currentTime().seconds ?? -1), " +
                "rate \(player?.rate ?? -1), display \(layer.isReadyForDisplay), " +
                "covers \(layer.frame.contains(view.saver.bounds)), ready \(view.ready())"
        }
        throw Failure("Cycle startup failed. " + summary.joined(separator: " / "))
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
        // The real saver must still dismiss on input. Count complete
        // launches only. An interruption must also pass normal teardown.
        var completed = 0, interrupted = 0
        while completed < 100 {
            guard interrupted < 40 else { throw Failure("Too much input for a continuous playback check") }
            // Wait with the players detached while someone is typing.
            // Repeated cold starts here would measure discarded work.
            while InputAge.seconds < 2 {
                guard CACurrentMediaTime() - start < 600 else { throw Failure("No quiet window for the next launch") }
                try await Task.sleep(for: .seconds(1))
            }
            let cycle = completed + 1
            let attempt = ProcessInfo.processInfo.systemUptime
            preview.start()
            let order = cycle.isMultiple(of: 2) ? views : Array(views.reversed())
            order.first!.start()
            try await Task.sleep(for: .milliseconds(36))
            for view in order.dropFirst() { view.start() }
            var active = try await waitForCycle(views, since: attempt)
            // Mimic a primary switch while both windows remain attached.
            if active && cycle.isMultiple(of: 20) && views.count > 1 && Set(screens.map(\.frame.size)).count == views.count {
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
                active = try await waitForCycle(views, since: attempt)
            }
            let before = views.map { $0.video.player?.currentTime().seconds ?? .nan }
            if active { try await Task.sleep(for: .milliseconds(150)) }
            guard preview.video.player == nil else { throw Failure("Thumbnail played in cycle \(cycle)") }
            if !active || InputAge.seconds < ProcessInfo.processInfo.systemUptime - attempt {
                interrupted += 1
                try preview.stop()
                for view in views { try view.stop() }
                print("Input interrupted launch", cycle, "at attempt", completed + interrupted)
                try await Task.sleep(for: .milliseconds(500))
                continue
            }
            for (view, t) in zip(views, before) {
                guard let player = view.video.player else {
                    throw Failure("Lost \(view.panel) player in cycle \(cycle)")
                }
                let after = player.currentTime().seconds
                guard after > t || (after < 0.25 && t > 44) else {
                    throw Failure("\(view.panel) stalled in cycle \(cycle) at \(t) → \(after), " +
                                  "control \(player.timeControlStatus.rawValue), rate \(player.rate)")
                }
            }
            peak = max(peak, LiveResources().rss)
            try preview.stop()
            try order.first!.stop()
            try await Task.sleep(for: .milliseconds(30))
            for view in order.dropFirst() { try view.stop() }
            try await Task.sleep(for: .milliseconds(380))
            completed = cycle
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
