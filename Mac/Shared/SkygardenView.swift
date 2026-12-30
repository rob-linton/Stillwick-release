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
    var playbackFailed: (() -> Void)?
    private let session: VillageSession
    private var progress = MovieProgress()
    private var showing = false
    private var duration = 0.0
    private var player: AVQueuePlayer?
    private var looper: AVPlayerLooper?
    private var loading: Task<Void, Never>?
    private let heldAudio = HeldMovieAudio()
    private var nightMix: NightMix?
    private var soundRequested = false
    private(set) var panel: StreetPanel = .market

    override convenience init(frame: NSRect) {
        self.init(frame: frame, session: .shared)
    }

    init(frame: NSRect, session: VillageSession) {
        self.session = session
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
        if showing {
            updateSound(at: session.runtime.state.elapsed)
            player?.isMuted = !soundRequested
        }
        session.join(self)
    }

    private func updateSound(at tick: Int) {
        guard soundRequested, let player else { nightMix?.silence(); return }
        if player.volume > 0 {
            let level = MarketAmbience.level(at: tick)
            if abs(player.volume - level) > 0.0001 { player.volume = level }
        }
        if let nightMix {
            let gains = MarketAmbience.night(at: tick, season: session.runtime.state.season)
            nightMix.post.set(PostAmbience.cue(session.runtime.state), folder: assets.resourceURL)
            nightMix.set(gains, folder: assets.resourceURL)
        }
    }

    /// A local decoder can stall without a host stop. Try one fresh queue
    /// at the current village phase, then fall back to the silent poster.
    @discardableResult
    func showMovie(at tick: Int) -> Bool {
        updateSound(at: tick)
        if showing || loading != nil {
            guard progress.due(at: tick) else { return true }
            let failed = looper?.status == .failed || player?.status == .failed ||
                         player?.currentItem?.status == .failed
            switch progress.observe(at: tick, seconds: player?.currentTime().seconds, failed: failed) {
            case .continuePlaying: return true
            case .stop: return false
            case .rebuild: releaseMovie()
            }
        }
        progress.begin(at: tick)
        if let player {
            heldAudio.restore()
            let offset = (Double(tick)/60).truncatingRemainder(dividingBy: duration)
            if abs(player.currentTime().seconds - offset) > 0.15 {
                player.seek(to: CMTime(seconds: offset, preferredTimescale: 600),
                            toleranceBefore: .zero, toleranceAfter: .zero)
            }
            player.isMuted = !soundRequested
            player.play()
            showing = true
            return true
        }
        guard let url = assets.url(forResource: panel.rawValue, withExtension: "mp4") else { return false }

        let market = panel == .market
        loading = Task { [weak self] in
            let asset = AVURLAsset(url: url)
            // Loading duration before creating a looper avoids blocking the saver host.
            let duration = try? await asset.load(.duration)
            let audio = market ? try? await asset.loadTracks(withMediaType: .audio).first : nil
            guard !Task.isCancelled, let self else { return }
            self.loading = nil
            guard let duration, duration.isNumeric, duration.seconds > 0 else { self.failPlayback(); return }
            self.duration = duration.seconds
            let queue = AVQueuePlayer()
            queue.preventsDisplaySleepDuringVideoPlayback = false
            queue.volume = MarketAmbience.level(at: self.session.runtime.state.elapsed)
            queue.isMuted = !self.soundRequested
            let item = AVPlayerItem(asset: asset)
            if let audio { self.nightMix = NightMix.attach(to: item, track: audio) }
            self.looper = AVPlayerLooper(player: queue, templateItem: item)
            self.player = queue
            self.attachVideo()
            self.video.player = queue
            self.showMovie(at: self.session.runtime.state.elapsed)
        }
        return true
    }

    func pause() {
        session.settle(holding: [self])
    }

    /// Hold the last decoded frame for the next idle period.
    func hold() {
        progress = MovieProgress()
        suspendMovie()
    }

    /// A desktop left visible at rest keeps its movie and still actors.
    /// Dismissals and short projection handoffs skip track changes.
    func freezeDesktop(_ state: VillageState) {
        if panel == .market, let player { heldAudio.suspend(in: player) }
        resident.pause(state)
    }

    private func suspendMovie() {
        showing = false
        loading?.cancel()
        loading = nil
        player?.isMuted = true
        player?.pause()
        nightMix?.silence()
    }

    /// A dismissed view must have no live queue or asynchronous start pending.
    func stop() {
        session.settle(removing: [self])
    }

    func failPlayback() {
        stop()
        playbackFailed?()
    }

    /// Called by VillageSession after it has withdrawn the display.
    func detach() {
        releaseMovie()
        resident.detach()
    }

    private func releaseMovie() {
        suspendMovie()
        nightMix?.stop()
        nightMix = nil
        heldAudio.discard()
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
