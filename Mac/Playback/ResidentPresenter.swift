import AppKit

@MainActor
final class ResidentPresenter {
    private var stage: VillageStage?
    private var frozen: RestingScene?

    func show(_ state: VillageState, panel: StreetPanel, images: CastArt, above video: CALayer) -> Int {
        if stage == nil {
            detach()
            stage = VillageStage(panel: panel, images: images)
            stage?.place(above: video)
        }
        return stage!.update(state, moving: true)
    }

    func place(above video: CALayer) {
        stage?.place(above: video)
        for layer in frozen?.layers ?? [] {
            if layer.superlayer !== video.superlayer { video.superlayer?.addSublayer(layer) }
            let scale = max(video.frame.width/layer.bounds.width, video.frame.height/layer.bounds.height)
            layer.position = CGPoint(x: video.frame.midX, y: video.frame.midY)
            layer.setAffineTransform(CGAffineTransform(scaleX: scale, y: scale))
        }
    }

    func pause(_ state: VillageState, keepFrame: Bool) {
        guard let stage else { return }
        if !keepFrame { detach(); return }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        _ = stage.update(state, moving: false)
        frozen = RestingScene(stage)
        self.stage = nil
        CATransaction.commit()
    }

    func detach() {
        for layer in stage?.layers ?? frozen?.layers ?? [] { layer.removeFromSuperlayer() }
        stage = nil
        frozen = nil
    }
}
