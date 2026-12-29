import AppKit
import QuartzCore

/// The market alone requests a resident. A cancelled load must never revive
/// a paused desktop or a dismissed saver. Hosts retain their own bookmark.
@MainActor
final class ResidentPresenter {
    private var overlay: ResidentLayer?
    private var loading: Task<Void, Never>?

    func place(in layer: CALayer, above video: CALayer) {
        overlay?.place(in: layer, above: video)
    }

    func play(assets: Bundle, defaults: UserDefaults?, above video: CALayer) {
        guard loading == nil else { return }
        if let overlay {
            overlay.start()
            return
        }
        loading = Task { [weak self, weak video] in
            guard !Task.isCancelled else { return }
            let art = await Task.detached(priority: .utility) { DeliveryArt.load(from: assets) }.value
            guard !Task.isCancelled, let self else { return }
            self.loading = nil
            guard let art, let video, let parent = video.superlayer else { return }
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            let overlay = ResidentLayer(art: art, defaults: defaults)
            self.overlay = overlay
            overlay.place(in: parent, above: video)
            overlay.start()
            CATransaction.commit()
        }
    }

    func pause() {
        loading?.cancel()
        loading = nil
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        overlay?.pause()
        CATransaction.commit()
    }

    func detach() {
        overlay?.stage.removeFromSuperlayer()
        overlay = nil
    }
}
