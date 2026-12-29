import AppKit
import QuartzCore

/// Verify the native geometry, contact points and depth changes even when a
/// build machine cannot present a window.
@main
@MainActor
struct DeliveryTests {
    static func main() {
        guard let bundle = Bundle(path: CommandLine.arguments[1]),
              let art = DeliveryArt.load(from: bundle) else { fatalError("Missing delivery artwork") }
        let route = art.route
        for sheet in [route.body, route.hair, route.heads, route.legs] {
            precondition(abs(sheet.rect(0).maxY - 1) < 0.00001)
            precondition(sheet.rect(sheet.columns * sheet.rows - 1).minY == 0)
            precondition(abs(sheet.rect(sheet.columns).maxY - sheet.rect(0).minY) < 0.00001)
            precondition(abs(sheet.anchor.x * sheet.width - sheet.pivot) < 0.00001)
            precondition(abs((1 - sheet.anchor.y) * sheet.height - sheet.foot) < 0.00001)
        }
        let parent = CALayer(), movie = CALayer()
        parent.addSublayer(movie)
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }
        let overlay = ResidentLayer(art: art, defaults: nil)
        for size in [CGSize(width: 1728, height: 1117), CGSize(width: 3440, height: 1440)] {
            parent.bounds = CGRect(origin: .zero, size: size)
            overlay.place(in: parent, above: movie)
            let frame = overlay.stage.frame
            precondition(frame.width >= size.width - 0.01 && frame.height >= size.height - 0.01)
            precondition(abs(frame.midX - size.width / 2) < 0.01 && abs(frame.midY - size.height / 2) < 0.01)
            precondition(abs(frame.width / frame.height - 1584.0 / 992.0) < 0.00001)
        }
        checkSprites(overlay, art)
        checkBridge(art)
        print("Resident artwork, shoe anchors, waist, hair, head pitch, bridge depth and rest passed")
    }

    static func checkSprites(_ overlay: ResidentLayer, _ art: DeliveryArt) {
        let route = art.route
        let first = route.frames[0]
        let layers = overlay.stage.sublayers!
        let stair = layers.first { $0.name == "Stillwick.StoneSteps" }!
        precondition(stair.frame == CGRect(x: 450, y: 154, width: 120, height: 100))
        precondition(stair.contents as AnyObject? === art.stair)
        let tracks: [KeyPath<Delivery.Frame, Delivery.Pose>] = [\.far, \.near, \.torso, \.hair, \.head]
        let sprites = Array(layers.suffix(tracks.count))
        precondition(sprites.map(\.name) == ["Stillwick.FarLeg", "Stillwick.NearLeg", "Stillwick.Apprentice",
                                            "Stillwick.Hair", "Stillwick.Head"])
        let sheets = [route.legs, route.legs, route.body, route.hair, route.heads]
        let artwork = [art.steps, art.steps, art.atlas, art.hair, art.head]
        precondition(overlay.stage.mask?.contents as AnyObject? === art.mask)
        overlay.start()
        overlay.start()
        let start = sprites[0].animation(forKey: "walk")!.beginTime
        for (i, sprite) in sprites.enumerated() {
            let track = tracks[i], sheet = sheets[i]
            let pose = first[keyPath: track]
            let isLeg = track == \.far || track == \.near
            precondition(sprite.contents as AnyObject? === artwork[i])
            precondition(sprite.position == CGPoint(x: pose.restX ?? first.x, y: 992 - (pose.restY ?? first.y)))
            precondition(sprite.contentsRect == sheet.rect(pose.rest))
            precondition(sprite.anchorPoint == sheet.anchor && sprite.bounds == sheet.bounds(size: first.size))
            guard let walk = sprite.animation(forKey: "walk") as? CAAnimationGroup,
                  let position = walk.animations?.first as? CAKeyframeAnimation,
                  let points = position.values as? [NSValue] else { fatalError("Missing walk") }
            precondition(walk.duration == route.duration && walk.preferredFrameRateRange.maximum == Float(route.fps))
            precondition(walk.beginTime == start && sprite.animationKeys() == ["walk"])
            precondition(position.keyPath == "position" && position.calculationMode == .linear)
            precondition(points.count == route.frames.count + 1 && points.first == points.last)
            for (point, frame) in zip(points, route.frames) {
                let pose = frame.facing < 0 && isLeg
                    ? (track == \.far ? frame.near : frame.far) : frame[keyPath: track]
                precondition(point.pointValue == CGPoint(x: pose.x, y: 992 - pose.y))
            }
            if isLeg {
                precondition(route.frames.indices.dropFirst().contains { i in
                    points[i] == points[i - 1] && route.frames[i].x != route.frames[i - 1].x
                }, "Shoe never stayed planted during travel")
            }
            if track == \.head || track == \.hair {
                let pitch = walk.animations!.last as! CAKeyframeAnimation
                precondition(sprite.zPosition == (track == \.hair ? 1.5 : 2))
                precondition(pitch.keyPath == "transform.rotation.z")
                precondition(pitch.isAdditive && pitch.calculationMode == .linear)
                let angles = pitch.values as! [NSNumber]
                precondition(angles.count == points.count && angles.first == angles.last)
                for (angle, frame) in zip(angles, route.frames) {
                    let pose = frame[keyPath: track]
                    precondition(angle.doubleValue == -pose.facing * pose.angle!)
                }
            }
        }
        let crossing = overlay.stage.mask?.animation(forKey: "crossing") as! CAKeyframeAnimation
        precondition(crossing.beginTime == start && crossing.calculationMode == .discrete)
        let boundaries = [0, route.bridge.enter, route.bridge.leave, route.duration]
        precondition(crossing.keyTimes == boundaries.map { NSNumber(value: $0 / route.duration) })
        let masks = crossing.values as! [CGImage]
        precondition(masks[0] === art.mask && masks[1] === art.bridgeMask && masks[2] === art.mask)
        overlay.pause()
        overlay.pause()
        precondition(layers.allSatisfy { $0.animationKeys()?.isEmpty ?? true })
        precondition(overlay.stage.mask?.animationKeys()?.isEmpty ?? true)
        precondition(sprites[0].position == sprites[1].position)
        precondition(sprites[2].position.y > sprites[0].position.y)
        for sprite in sprites.suffix(2) {
            precondition(sprite.position.y > sprites[2].position.y)
            precondition(sprite.transform.m12 == 0 && sprite.transform.m21 == 0)
            precondition(sprite.transform.m11 == sprites[2].transform.m11)
        }
    }

    static func checkBridge(_ art: DeliveryArt) {
        let suite = "com.rob-linton.stillwick.BridgeTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        // Restore on the way back. The moving hair stays in screen space,
        // while the standing drawing must mirror with the left-facing coat.
        let route = art.route
        let index = route.frames.indices.first { i in
            let time = (Double(i) + 0.5) / Double(route.fps)
            return (route.bridge.enter..<route.bridge.leave).contains(time) && route.frames[i].facing < 0
        }!
        let clock = WalkClock(duration: route.duration, defaults: defaults)
        clock.start(at: 0)
        clock.pause(at: (Double(index) + 0.5) / Double(route.fps))
        let restored = ResidentLayer(art: art, defaults: defaults)
        precondition(restored.stage.mask?.contents as AnyObject? === art.bridgeMask)
        let layer = restored.stage.sublayers!.first { $0.name == "Stillwick.Hair" }!
        let pose = route.frames[index].hair
        precondition(layer.contentsRect == route.hair.rect(pose.rest))
        precondition(layer.position == CGPoint(x: pose.restX!, y: 992 - pose.restY!))
        precondition(CATransform3DEqualToTransform(layer.transform, CATransform3DMakeScale(-1, 1, 1)))
    }
}
