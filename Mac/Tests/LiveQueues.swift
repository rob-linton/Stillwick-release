import AppKit
import AVFoundation

extension LivePlayback {
    /// Exercise the three movie queues on a Mac with fewer physical displays.
    /// Suppress output at the player before testing the sound opt-in.
    static func testQueues() async throws {
        // Give Core Animation a window context. A detached layer tree can
        // discard its animations even while AVFoundation decodes offscreen.
        let windows = StreetPanel.allCases.map { _ in
            NSWindow(contentRect: CGRect(x: 0, y: 0, width: 1024, height: 600),
                     styleMask: .borderless, backing: .buffered, defer: false)
        }
        let views = zip(StreetPanel.allCases, windows).map { panel, window in
            let view = SkygardenView(frame: CGRect(x: 0, y: 0, width: 1024, height: 600))
            window.contentView = view
            view.show(panel)
            view.play(sound: false)
            return view
        }
        defer {
            views.forEach { $0.stop() }
            windows.forEach { $0.contentView = nil }
        }
        let layers = try views.map { try videoLayer(in: $0) }
        try await wait("At least one movie did not advance") {
            layers.allSatisfy { ($0.player?.currentTime().seconds ?? 0) > 0.3 }
        }
        let session = VillageSession.shared
        var expected = Set(StreetPanel.allCases)
        guard Set(session.visible) == expected else { throw Failure("Missed a visible screen") }
        for (view, layer) in zip(views, layers) {
            guard let player = layer.player as? AVQueuePlayer, player.rate > 0, player.isMuted,
                  !player.preventsDisplaySleepDuringVideoPlayback,
                  let asset = player.currentItem?.asset as? AVURLAsset,
                  asset.url.lastPathComponent == view.panel.rawValue + ".mp4" else {
                throw Failure("Wrong queue or power settings for \(view.panel)")
            }
            player.volume = 0
            try await checkResident(layer, panel: view.panel)
            view.play(sound: true)
            guard player.isMuted == (view.panel != .market) else { throw Failure("Wrong sound owner") }
            view.pause()
            expected.remove(view.panel)
            guard Set(session.visible) == expected else { throw Failure("Covered street still active") }
            guard player.rate == 0 && player.isMuted else { throw Failure("Pause did not mute and stop") }
            try checkRest(layer)
            view.play(sound: false)
            guard Set(session.visible) == expected.union([view.panel]) else { throw Failure("Missed a returning street") }
            try await checkResident(layer, panel: view.panel)
            if view.panel == .market { try await testHeldAudio(view, player) }
            view.stop()
            try stopped(layer, player)
        }
        try await wait("Village continued after all three screens left") { session.resting && session.visible.isEmpty }
        print("Three simultaneous queues, one audio route, pause and stop passed")
        try await testStalledQueue(views[0], alongside: views[1])
        try await testDesktopRest()
    }

    private static func testStalledQueue(_ wing: SkygardenView, alongside market: SkygardenView) async throws {
        let session = VillageSession.shared
        wing.play(sound: false)
        market.play(sound: false)
        try await wait("Queues did not rejoin") {
            wing.video.player?.rate == 1 && market.video.player?.rate == 1
        }
        guard let first = wing.video.player as? AVQueuePlayer,
              let neighbour = market.video.player else { throw Failure("Missing queues") }

        // Freeze the decoder without revoking the view's playback request.
        // An explicit view.pause() must never be treated as a failed decoder.
        first.pause()
        try await wait("The stalled wing was not recovered", attempts: 160) {
            wing.video.player !== first && wing.video.player?.rate == 1
        }
        guard let replacement = wing.video.player as? AVQueuePlayer, replacement.isMuted,
              first.items().isEmpty, first.isMuted else { throw Failure("Queue recovery left stale playback") }
        try await wait("Rebuilt wing lost the shared clock") {
            let phase = (Double(session.runtime.state.elapsed) / 60).truncatingRemainder(dividingBy:45)
            return abs(replacement.currentTime().seconds - phase) < 1.1
        }
        replacement.pause()
        try await wait("Second stall did not revert to a poster", attempts: 160) {
            wing.video.player == nil && session.visible == [.market]
        }
        guard replacement.items().isEmpty, market.video.player === neighbour, neighbour.rate == 1,
              neighbour.isMuted else { throw Failure("A failed wing interrupted the market") }
        market.stop()
        try await wait("A decoder repair kept the session awake") { session.resting }
        print("Bounded queue recovery, resynchronisation and independent poster fallback passed")
    }
}
