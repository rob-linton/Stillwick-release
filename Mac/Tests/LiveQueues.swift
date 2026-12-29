import AppKit
import AVFoundation

extension LivePlayback {
    /// Exercise the three movie queues on a Mac with fewer physical displays.
    /// Suppress output at the player before testing the sound opt-in.
    static func testQueues() async throws {
        let views = StreetPanel.allCases.map { panel in
            let view = SkygardenView(frame: CGRect(x: 0, y: 0, width: 1024, height: 600))
            view.show(panel)
            view.play(sound: false)
            return view
        }
        defer { views.forEach { $0.stop() } }
        let layers = try views.map { try videoLayer(in: $0) }
        try await wait("At least one movie did not advance") {
            layers.allSatisfy { ($0.player?.currentTime().seconds ?? 0) > 0.3 }
        }
        for (view, layer) in zip(views, layers) {
            guard let player = layer.player as? AVQueuePlayer, player.rate > 0, player.isMuted,
                  !player.preventsDisplaySleepDuringVideoPlayback,
                  let asset = player.currentItem?.asset as? AVURLAsset,
                  asset.url.lastPathComponent == view.panel.rawValue + ".mp4" else {
                throw Failure("Wrong queue or power settings for \(view.panel)")
            }
            player.volume = 0
            view.play(sound: true)
            guard player.isMuted == (view.panel != .market) else { throw Failure("Wrong sound owner") }
            view.pause()
            guard player.rate == 0 && player.isMuted else { throw Failure("Pause did not mute and stop") }
            view.stop()
            try stopped(layer, player)
        }
        print("Three simultaneous queues, one audio route, pause and stop passed")
    }
}
