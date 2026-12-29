import AppKit
import AVFoundation
import ScreenSaver

extension LivePlayback {
    static func testSaver() async throws {
        guard let bundle = Bundle(path: CommandLine.arguments[1]), bundle.load(),
              let saver = bundle.principalClass as? ScreenSaverView.Type,
              let identifier = bundle.bundleIdentifier else { throw Failure("Cannot load saver") }
        guard let settings = ScreenSaverDefaults(forModuleWithName: identifier),
              !settings.bool(forKey: "sound") else {
            print("Skipping live saver because silent playback cannot be guaranteed")
            return
        }
        var windows = [NSWindow]()
        defer { windows.forEach { $0.close() } }
        var running = [(ScreenSaverView, AVPlayerLayer, NSScreen)]()
        for screen in StreetPanel.screens {
            let frame = NSRect(x: screen.frame.midX - 320, y: screen.frame.midY - 200, width: 640, height: 400)
            let window = NSWindow(contentRect: frame, styleMask: .borderless, backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            window.ignoresMouseEvents = true
            windows.append(window)
            try await testPreview(saver, in: window)
            guard let view = saver.init(frame: NSRect(origin: .zero, size: frame.size), isPreview: false),
                  let scene = view.subviews.first else { throw Failure("Missing saver scene") }
            window.contentView = view
            let video = try videoLayer(in: scene)
            running.append((view, video, screen))
        }
        for (view, _, _) in running {
            view.startAnimation()
            view.startAnimation()
        }
        defer { running.forEach { $0.0.stopAnimation() } }
        var players = [AVQueuePlayer]()
        for (_, video, screen) in running { players.append(try await playing(video, on: screen)) }
        for (index, (view, video, _)) in running.enumerated() {
            guard view.isAnimating else { throw Failure("Another screen displaced the saver") }
            view.stopAnimation()
            view.animateOneFrame()
            try stopped(video, players[index])
            view.startAnimation()
            windows[index].contentView = nil
        }
        try await Task.sleep(for: .milliseconds(250))
        guard running.allSatisfy({ !$0.0.isAnimating && $0.1.player == nil }) else {
            throw Failure("Saver restarted after detach")
        }
        print("Windowed saver passed preview, playback, dismissal and detachment")
    }

    static func testPreview(_ saver: ScreenSaverView.Type, in window: NSWindow) async throws {
        guard let view = saver.init(frame: NSRect(origin: .zero, size: window.frame.size), isPreview: true),
              let scene = view.subviews.first else { throw Failure("Missing saver preview") }
        window.contentView = view
        window.orderFrontRegardless()
        try await wait("Saver window was covered") { window.occlusionState.contains(.visible) }
        let video = try videoLayer(in: scene)
        view.startAnimation()
        defer { view.stopAnimation() }
        try await Task.sleep(for: .milliseconds(250))
        guard video.player == nil, walkStage(video) == nil else {
            throw Failure("Saver preview started playback or a resident")
        }
    }
}
