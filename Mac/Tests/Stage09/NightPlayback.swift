import AVFoundation
import Synchronization

extension NightTests {
    static func playback(motion: URL, folder: URL) async throws {
        let movie = AVURLAsset(url: motion.appendingPathComponent("Skygarden.mp4"))
        let duration = try await movie.load(.duration)
        let track = try await movie.loadTracks(withMediaType: .audio).first!
        let item = AVPlayerItem(asset: movie)
        let mix = NightMix.attach(to: item, track: track)!
        let player = AVQueuePlayer()
        player.preventsDisplaySleepDuringVideoPlayback = false
        player.isMuted = true
        player.volume = 0
        let looper = AVPlayerLooper(player: player, templateItem: item)
        defer {
            player.isMuted = true
            player.pause()
            mix.stop()
            looper.disableLooping()
            player.removeAllItems()
        }
        let first = player.currentItem!
        print("Muted test:", player.items().count, "replicas,", player.items().filter { $0.audioMix != nil }.count, "mixes")
        let position = CMTime(seconds: duration.seconds-4, preferredTimescale: 600)
        await player.seek(to: position, toleranceBefore: .zero, toleranceAfter: .zero)
        player.play()
        try await Task.sleep(for: .milliseconds(350))
        precondition(!mix.ready)
        mix.set((0.35, 0.5, 1), folder: folder)
        player.isMuted = false  // player volume remains zero throughout
        var count = 0
        for _ in 0..<170 {
            try await Task.sleep(for: .milliseconds(50))
            precondition(player.volume == 0 && player.status != .failed)
            if player.currentItem === first {
                count = mix.mixed.load(ordering: .relaxed)
            } else if player.currentTime().seconds > 0.65 { break }
        }
        player.isMuted = true
        player.pause()
        mix.silence()
        let total = mix.mixed.load(ordering: .relaxed)
        print("Muted mixer frames", count, "+", total - count, "through rollover,",
              "last source frame", mix.stamp.load(ordering: .relaxed))
        precondition(count > 0 && total > count && player.currentItem !== first)
        try await Task.sleep(for: .milliseconds(400))
        precondition(total == mix.mixed.load(ordering: .relaxed))
    }
}
