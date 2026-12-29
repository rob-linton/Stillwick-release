import QuartzCore
import CoreMedia
import AppKit
import AVFoundation

/// Owned by one presentation only. The saver resolves its own resources
/// even when the system loads it inside another process.
@MainActor
final class SkygardenView: NSView {
    private let assets = Bundle(for: SkygardenView.self)
    private let video = AVPlayerLayer()
    private var player: AVQueuePlayer?
    private var looper: AVPlayerLooper?
    private var loading: Task<Void, Never>?
    private var soundRequested = false

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.backgroundColor = NSColor(calibratedRed: 0.06, green: 0.09, blue: 0.13, alpha: 1).cgColor
        if let url = assets.url(forResource: "sky", withExtension: "jpg"),
           let image = NSImage(contentsOf: url) {
            layer?.contents = image.cgImage(forProposedRect: nil, context: nil, hints: nil)
            layer?.contentsGravity = .resizeAspect
        }
        video.videoGravity = .resizeAspect
        video.frame = bounds
        layer?.addSublayer(video)
    }

    required init?(coder: NSCoder) { nil }

    override func layout() {
        super.layout()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        video.frame = bounds
        CATransaction.commit()
    }

    func play(sound: Bool) {
        soundRequested = sound
        if let player {
            player.isMuted = !sound
            if player.rate == 0 { player.play() }
            return
        }
        guard loading == nil,
              let url = assets.url(forResource: "Skygarden", withExtension: "mp4")
        else { return }

        loading = Task { [weak self] in
            let asset = AVURLAsset(url: url)
            // Loading duration before creating a looper avoids blocking the saver host.
            let duration = try? await asset.load(.duration)
            guard !Task.isCancelled, let self else { return }
            self.loading = nil
            guard let duration, duration.isNumeric, duration.seconds > 0 else { return }
            let queue = AVQueuePlayer()
            queue.preventsDisplaySleepDuringVideoPlayback = false
            queue.volume = 0.42
            queue.isMuted = !self.soundRequested
            self.looper = AVPlayerLooper(player: queue, templateItem: AVPlayerItem(asset: asset))
            self.player = queue
            self.video.player = queue
            queue.play()
        }
    }

    /// Hold the last decoded frame and keep its place for the next idle period.
    func pause() {
        loading?.cancel()
        loading = nil
        player?.isMuted = true
        player?.pause()
    }

    /// A dismissed view must have no live queue or asynchronous start pending.
    func stop() {
        pause()
        looper?.disableLooping()
        looper = nil
        video.player = nil
        player?.removeAllItems()
        player = nil
    }

    override func viewWillMove(toWindow newWindow: NSWindow?) {
        if newWindow == nil { stop() }
        super.viewWillMove(toWindow: newWindow)
    }
}
