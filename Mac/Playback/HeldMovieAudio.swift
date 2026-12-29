import AVFoundation

/// A muted, paused market movie can still wake the host twice a second.
/// Keep its current video frame and looper, but suspend the audio tracks
/// already available on the queue. Never wait for future replicas.
@MainActor
final class HeldMovieAudio {
    private let disabled = NSHashTable<AVPlayerItemTrack>(options: [.weakMemory, .objectPointerPersonality])

    func suspend(in player: AVQueuePlayer) {
        guard player.isMuted, player.rate == 0 else { return }
        for item in player.items() {
            for track in item.tracks where track.isEnabled && track.assetTrack?.mediaType == .audio {
                disabled.add(track)
                track.isEnabled = false
            }
        }
    }

    /// Restore only tracks we changed, even when resuming silently. The
    /// sound preference can change later without restarting the movie.
    func restore() {
        for track in disabled.allObjects { track.isEnabled = true }
        discard()
    }

    func discard() { disabled.removeAllObjects() }
}
