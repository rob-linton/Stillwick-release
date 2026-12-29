import AppKit
import AVFoundation

extension LivePlayback {
    /// The market has the only audio track. Exercise its real replicas at
    /// zero test volume, including the item that returns after a full round.
    static func testHeldAudio(_ market: SkygardenView, _ queue: AVQueuePlayer) async throws {
        func tracks(_ item: AVPlayerItem, _ type: AVMediaType) -> [AVPlayerItemTrack] {
            item.tracks.filter { $0.assetTrack?.mediaType == type }
        }
        func presents(_ item: AVPlayerItem, audio: Bool) -> Bool {
            let sound = tracks(item, .audio)
            return !sound.isEmpty && sound.allSatisfy { $0.isEnabled == audio } &&
                tracks(item, .video).contains { $0.isEnabled }
        }
        let count = queue.items().count
        guard market.panel == .market, count > 1, queue.volume == 0, queue.isMuted else {
            throw Failure("Missing silent market loop")
        }
        for _ in 0..<count {
            guard let item = queue.currentItem, presents(item, audio: true) else {
                throw Failure("Market lost its audio track")
            }
            market.pause()
            market.pause()
            try await Task.sleep(for: .milliseconds(150))
            let frozen = queue.currentTime()
            guard frozen.isNumeric, queue.currentItem === item, queue.rate == 0, queue.isMuted,
                  market.video.isReadyForDisplay, presents(item, audio: false) else {
                throw Failure("Held film lost its frame or retained active audio")
            }
            try await Task.sleep(for: .milliseconds(200))
            guard queue.currentTime() == frozen else { throw Failure("Paused market moved") }

            market.play(sound: false)
            try await wait("Original market loop did not resume") {
                market.video.player === queue && queue.currentItem === item && queue.rate == 1 &&
                    queue.isMuted && presents(item, audio: true)
            }
            guard queue.volume == 0 else { throw Failure("Test volume changed") }
            market.play(sound: true)
            let optedIn = !queue.isMuted && presents(item, audio: true)
            market.play(sound: false)
            guard optedIn && queue.isMuted else { throw Failure("Sound opt-in lost on resume") }

            let end = CMTime(seconds: 44.6, preferredTimescale: 600)
            guard await queue.seek(to: end, toleranceBefore: .zero, toleranceAfter: .zero)
            else { throw Failure("Loop check seek failed") }
            try await wait("Market did not advance to a playable replica") {
                guard let next = queue.currentItem, next !== item else { return false }
                return presents(next, audio: true) && queue.rate == 1 && queue.isMuted &&
                    market.video.isReadyForDisplay && queue.currentTime().seconds > 0.05
            }
        }
        print("Held frames, audio restoration and", count, "market loop changes passed")
    }
}
