import AppKit
import QuartzCore

extension ResidentLayer {
    func configure(for panel: StreetPanel) {
        if panel == .market { return }
        stage.name = "Stillwick.StreetWalk"
        stage.bounds.size = StreetJourney.size(for: panel)
        mask.frame = stage.bounds
        for layer in stage.sublayers ?? [] where layer.name == "Stillwick.StoneSteps" || layer === tray {
            layer.removeFromSuperlayer()
        }
    }

    func stand(_ run: WalkingPath.Run?, index: Int, resting: Bool, images: CastArt) {
        mask.removeAllAnimations()
        for sprite in sprites {
            sprite.layer.removeAllAnimations()
            sprite.layer.isHidden = run == nil
        }
        guard let run else {
            mask.contents = art.mask
            return
        }
        let frame = run.frames[index]
        mask.contents = images.mask(run.masks[index])
        for part in sprites {
            let pose = route.track(part.pose, at: frame)
            let layer = part.layer
            let face = resting ? frame.facing : pose.facing
            let angle = resting ? 0 : -(pose.angle ?? 0)
            let x = resting ? pose.restX ?? frame.x : pose.x
            let y = resting ? pose.restY ?? frame.y : pose.y
            layer.bounds = part.sheet.bounds(size: resting ? frame.size : pose.size)
            layer.position = CGPoint(x: x, y: stage.bounds.height - y)
            layer.contentsRect = part.sheet.rect(resting ? pose.rest : pose.cell)
            layer.transform = CATransform3DRotate(CATransform3DMakeScale(face,1,1),angle,0,0,1)
            if part.pose == \.far { layer.zPosition = frame.facing < 0 ? 0.5 : 0 }
        }
    }

    /// Submit one finite animation per visible segment. Holding the final
    /// drawing until the next transaction avoids flashes on a late callback.
    func walk(_ run: WalkingPath.Run, index: Int, images: CastArt) {
        stand(run, index: index, resting: false, images: images)
        let now = stage.convertTime(CACurrentMediaTime(), from: nil)
        let length = Double(run.frames.count) / 60
        func schedule(_ motion: CAAnimation, on target: CALayer, key: String) {
            motion.duration = length
            motion.beginTime = now
            motion.timeOffset = Double(index)/60
            motion.isRemovedOnCompletion = false
            motion.fillMode = .forwards
            motion.preferredFrameRateRange = CAFrameRateRange(minimum: 12, maximum: 60, preferred: 60)
            target.add(motion, forKey: key)
        }
        for part in sprites {
            let keys = route.walking(part.pose, on: part.sheet, segment: run.frames, height: stage.bounds.height)
            schedule(keys, on: part.layer, key: "walk")
        }
        let changes = run.masks.indices.filter { $0 == 0 || run.masks[$0] != run.masks[$0-1] }
        let depth = CAKeyframeAnimation(keyPath: "contents")
        depth.values = changes.map { images.mask(run.masks[$0]) }
        depth.calculationMode = .discrete
        depth.keyTimes = changes.map { NSNumber(value: Double($0)/Double(run.frames.count)) } + [1]
        schedule(depth, on: mask, key: "crossing")
    }
}
