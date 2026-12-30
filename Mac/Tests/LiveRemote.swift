import AppKit
import AVFoundation
import ScreenSaver

/// Exercise the case where all of the system host's windows report the same
/// screen. These in-memory windows are never ordered onto the actual desktop.
@MainActor final class RemoteWindow: NSWindow {
    override var screen: NSScreen? { NSScreen.screens.first }
    override var occlusionState: NSWindow.OcclusionState { .visible }
    override var isVisible: Bool { true }
}

extension LivePlayback {
    private static func scrolls(_ scene: CALayer?) -> [CALayer] {
        scene?.sublayers?.filter { $0.name == "Stillwick.VillageScroll" } ?? []
    }

    private static func checkScroll(_ video: AVPlayerLayer, expected: Bool) throws {
        guard let scene = video.superlayer else { throw Failure("Detached remote movie") }
        let matches = scrolls(scene)
        guard matches.count == (expected ? 1 : 0) else {
            throw Failure("Expected exactly one welcome scroll on the leftmost street")
        }
        guard let scroll = matches.first else { return }
        // The video extends beyond the viewport on cropped displays. Measure
        // offsets from the visible bounds, using the AppKit bottom origin.
        let bounds = scene.bounds, frame = scroll.frame
        guard !scroll.isHidden, scroll.opacity > 0, !frame.isEmpty, bounds.contains(frame),
              frame.minX - bounds.minX < bounds.width * 0.1,
              bounds.maxY - frame.maxY < bounds.height * 0.1,
              scroll.zPosition > 20, let content = scroll.contents,
              CFGetTypeID(content as CFTypeRef) == CGImage.typeID else {
            throw Failure("Missing or misplaced welcome scroll above the daylight layer")
        }
        // Sample the actual drawing, including its transparent margins.
        guard let sample = CGContext(data: nil, width: 32, height: 32, bitsPerComponent: 8,
                                     bytesPerRow: 128, space: CGColorSpaceCreateDeviceRGB(),
                                     bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let data = sample.data else { throw Failure("Cannot sample the welcome scroll") }
        sample.draw(content as! CGImage, in: CGRect(x: 0, y: 0, width: 32, height: 32))
        let bytes = data.assumingMemoryBound(to: UInt8.self)
        let alpha = stride(from: 3, to: 4096, by: 4).map { bytes[$0] }
        guard alpha.contains(where: { $0 < 32 }), alpha.contains(where: { $0 > 192 }) else {
            throw Failure("Welcome scroll must have both artwork and transparent margins")
        }
    }

    static func testRemote(sound: Bool) async throws {
        guard let bundle = Bundle(path: CommandLine.arguments[1]), bundle.load(),
              let saver = bundle.principalClass as? ScreenSaverView.Type,
              let id = bundle.bundleIdentifier,
              let settings = ScreenSaverDefaults(forModuleWithName: id) else {
            throw Failure("Cannot load screen saver and its defaults")
        }
        // A registration default lives only in this test process.
        settings.register(defaults: ["sound": sound])
        guard settings.bool(forKey: "sound") == sound else {
            throw Failure("This test host already has a conflicting sound setting")
        }
        let screens = StreetPanel.screens
        let expected = Set(screens.map(StreetPanel.panel(for:)))
        var windows = [RemoteWindow]()
        var views = [(ScreenSaverView, AVPlayerLayer)]()
        defer {
            views.forEach { $0.0.stopAnimation() }
            windows.forEach { $0.contentView = nil }
        }
        for screen in screens.reversed() {
            let frame = CGRect(origin: .zero, size: screen.frame.size)
            let window = RemoteWindow(contentRect: frame, styleMask: .borderless, backing: .buffered, defer: false)
            guard let view = saver.init(frame: frame, isPreview: false),
                  let scene = view.subviews.first else { throw Failure("Missing remote scene") }
            window.contentView = view
            view.layoutSubtreeIfNeeded()
            windows.append(window)
            views.append((view, try videoLayer(in: scene)))
        }
        // Recreate the host ordering seen on the second full-screen launch.
        // Animation starts before the final window context is in place.
        for (view, layer) in views {
            view.startAnimation()
            view.animateOneFrame()
            layer.removeFromSuperlayer()
            layer.frame = .zero
        }
        try await Task.sleep(for: .milliseconds(150))
        guard views.allSatisfy({ $0.1.player == nil }) else {
            throw Failure("Started playback while the host was still installing its windows")
        }
        // Startup must also work if the host supplies no further initial tick.
        try await wait("Remote queues did not advance. Avoid input during this test.") {
            views.allSatisfy { ($0.1.player?.currentTime().seconds ?? 0) > 0.4 }
        }
        // Continue delivering the real host cadence during the cold atlas
        // decode and the optional nine-second sound test.
        let renewal = Task { @MainActor in
            while !Task.isCancelled {
                for (view, _) in views { view.animateOneFrame() }
                try? await Task.sleep(for: .milliseconds(500))
            }
        }
        defer { renewal.cancel() }
        var playing = Set<StreetPanel>()
        let leftmost: StreetPanel = expected.contains(.west) ? .west : .market
        for (view, layer) in views {
            guard let player = layer.player as? AVQueuePlayer, player.rate > 0,
                  let movie = player.currentItem?.asset as? AVURLAsset,
                  let panel = StreetPanel(rawValue: movie.url.deletingPathExtension().lastPathComponent),
                  player.isMuted == (!sound || panel != .market),
                  layer.superlayer === view.subviews.first?.layer, !layer.bounds.isEmpty,
                  layer.frame.contains(view.bounds) else { throw Failure("Remote panel mismatch") }
            let candidates = screens.filter { $0.frame.size == view.bounds.size }
            guard candidates.contains(where: { StreetPanel.panel(for: $0) == panel }) else {
                throw Failure("Movie did not match its remote display size")
            }
            playing.insert(panel)
            try await checkResident(layer, panel: panel)
            try checkScroll(layer, expected: panel == leftmost)
            print("Simulated remote view", view.bounds.size, panel.rawValue, "muted", player.isMuted)
        }
        guard playing == expected else { throw Failure("Duplicate or missing remote panels") }
        // Include the first koi landing at 7.5 seconds in an audible run.
        if sound { try await Task.sleep(for: .seconds(9)) }
        for (view, layer) in views {
            guard let player = layer.player as? AVQueuePlayer else { throw Failure("Playback was interrupted") }
            let scene = layer.superlayer
            view.stopAnimation()
            view.animateOneFrame()
            try stopped(layer, player)
            guard scrolls(scene).isEmpty else { throw Failure("Welcome scroll survived dismissal") }
        }
        print("Remote sizing, single welcome scroll on", leftmost.rawValue, "sound selection and dismissal passed")
    }
}
