import QuartzCore
import CoreMedia
import AppKit
import AVFoundation

/// Owned by one presentation only. The saver resolves its own resources
/// even when the system loads it inside another process.
@MainActor
final class SkygardenView: NSView {
    let assets = Bundle(for: SkygardenView.self)
    let video = AVPlayerLayer()
    let resident = ResidentPresenter()
    private var showing = false
    private var duration = 0.0
    private var player: AVQueuePlayer?
    private var looper: AVPlayerLooper?
    private var loading: Task<Void, Never>?
    private var soundRequested = false
    private(set) var panel: StreetPanel = .market

    override init(frame: NSRect) {
        super.init(frame: frame)
        wantsLayer = true
        layer?.backgroundColor = NSColor(calibratedRed: 0.06, green: 0.09, blue: 0.13, alpha: 1).cgColor
        layer?.masksToBounds = true
        layer?.contentsGravity = .resizeAspectFill
        show(.market)
        video.videoGravity = .resizeAspectFill
        attachVideo()
    }

    required init?(coder: NSCoder) { nil }

    func show(_ next: StreetPanel) {
        guard next != panel || layer?.contents == nil else { return }
        stop()
        panel = next
        attachVideo()
        guard let url = assets.url(forResource: panel.poster, withExtension: "jpg"),
              let image = NSImage(contentsOf: url) else { return }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        layer?.contents = image.cgImage(forProposedRect: nil, context: nil, hints: nil)
        CATransaction.commit()
    }

    override func layout() {
        super.layout()
        attachVideo()
    }

    // The remote saver host can replace the backing layer when it reorders
    // its windows. Bind the player to the current layer at playback time.
    private func attachVideo() {
        guard let layer else { return }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        if video.superlayer !== layer {
            video.removeFromSuperlayer()
            layer.addSublayer(video)
        }
        video.frame = StreetViewport.rect(panel, in: bounds)
        resident.place(above: video)
        CATransaction.commit()
    }

    func play(sound: Bool) {
        soundRequested = sound && panel == .market
        if showing { player?.isMuted = !soundRequested }
        VillageSession.shared.join(self)
    }

    func showMovie(at tick: Int) {
        if showing { return }
        if let player {
            let offset = (Double(tick)/60).truncatingRemainder(dividingBy: duration)
            if abs(player.currentTime().seconds - offset) > 0.15 {
                player.seek(to: CMTime(seconds: offset, preferredTimescale: 600),
                            toleranceBefore: .zero, toleranceAfter: .zero)
            }
            player.isMuted = !soundRequested
            player.play()
            showing = true
            return
        }
        guard loading == nil,
              let url = assets.url(forResource: panel.rawValue, withExtension: "mp4")
        else { return }

        loading = Task { [weak self] in
            let asset = AVURLAsset(url: url)
            // Loading duration before creating a looper avoids blocking the saver host.
            let duration = try? await asset.load(.duration)
            guard !Task.isCancelled, let self else { return }
            self.loading = nil
            guard let duration, duration.isNumeric, duration.seconds > 0 else { self.pause(); return }
            self.duration = duration.seconds
            let queue = AVQueuePlayer()
            queue.preventsDisplaySleepDuringVideoPlayback = false
            queue.volume = 0.42
            queue.isMuted = !self.soundRequested
            self.looper = AVPlayerLooper(player: queue, templateItem: AVPlayerItem(asset: asset))
            self.player = queue
            self.attachVideo()
            self.video.player = queue
            self.showMovie(at: VillageSession.shared.runtime.state.elapsed)
        }
    }

    func pause() {
        hold()
        VillageSession.shared.leave(self, keepFrame: true)
    }

    /// Hold the last decoded frame for the next idle period.
    func hold() {
        showing = false
        loading?.cancel()
        loading = nil
        player?.isMuted = true
        player?.pause()
    }

    /// A dismissed view must have no live queue or asynchronous start pending.
    func stop() {
        hold()
        VillageSession.shared.leave(self, keepFrame: false)
        resident.detach()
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
