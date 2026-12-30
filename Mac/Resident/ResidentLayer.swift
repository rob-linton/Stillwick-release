import AppKit
import QuartzCore

/// One composited market overlay, attached above the existing movie player.
@MainActor
final class ResidentLayer {
    struct Sprite {
        let layer: CALayer
        let original: CGImage
        let pose: KeyPath<Delivery.Frame, Delivery.Pose>
        let sheet: Delivery.Sheet
    }

    let stage = CALayer()
    let mask = CALayer()
    let tray = CALayer()
    private(set) var sprites = [Sprite]()
    let art: DeliveryArt
    var route: Delivery { art.route }
    private let clock: WalkClock
    private var moving = false

    init(art: DeliveryArt, defaults: UserDefaults?) {
        self.art = art
        clock = WalkClock(duration: art.route.duration, defaults: defaults)
        stage.name = "Stillwick.MarketWalk"
        stage.zPosition = 1
        stage.bounds = CGRect(origin: .zero, size: Delivery.market)
        mask.frame = stage.bounds
        stage.mask = mask
        let stair = CALayer()
        stair.name = "Stillwick.StoneSteps"
        stair.frame = CGRect(x: 450, y: Delivery.market.height - 738 - 100, width: 120, height: 100)
        stair.contents = art.stair
        stage.addSublayer(stair)
        let table = route.tray
        tray.name = "Stillwick.Loaves"
        tray.frame = CGRect(x: table.x, y: Delivery.market.height - table.y - table.height,
                            width: table.width, height: table.height)
        tray.contents = art.loaves
        stage.addSublayer(tray)
        add("FarLeg", \.far, route.legs, art.steps)
        add("NearLeg", \.near, route.legs, art.steps)
        add("Apprentice", \.torso, route.body, art.atlas)
        add("Hair", \.hair, route.hair, art.hair)
        add("Head", \.head, route.heads, art.head)
        hold(at: clock.position(at: 0))
    }

    private func add(_ name: String, _ pose: KeyPath<Delivery.Frame, Delivery.Pose>,
                     _ sheet: Delivery.Sheet, _ image: CGImage) {
        let layer = CALayer()
        layer.name = "Stillwick." + name
        if pose == \.torso { layer.zPosition = 1 }
        if pose == \.hair { layer.zPosition = 1.5 }
        if pose == \.head { layer.zPosition = 2 }
        layer.contents = image
        layer.anchorPoint = sheet.anchor
        stage.addSublayer(layer)
        sprites.append(Sprite(layer: layer, original: image, pose: pose, sheet: sheet))
    }

    func place(in parent: CALayer, above video: CALayer) {
        if stage.superlayer !== parent { parent.insertSublayer(stage, above: video) }
        let size = parent.bounds.size
        let scale = max(size.width / stage.bounds.width, size.height / stage.bounds.height)
        stage.position = CGPoint(x: parent.bounds.midX, y: parent.bounds.midY)
        stage.setAffineTransform(CGAffineTransform(scaleX: scale, y: scale))
    }

    func start() {
        guard !moving else { return }
        let now = CACurrentMediaTime()
        let offset = clock.start(at: now)
        let begin = stage.convertTime(now, from: nil)
        let fps = Float(route.fps)
        func play(_ animation: CAAnimation, on layer: CALayer, key: String) {
            animation.duration = route.duration
            animation.repeatCount = .infinity
            animation.preferredFrameRateRange = CAFrameRateRange(minimum: min(12, fps), maximum: fps, preferred: fps)
            animation.beginTime = begin
            animation.timeOffset = offset
            layer.add(animation, forKey: key)
        }
        for sprite in sprites {
            play(route.walking(sprite.pose, on: sprite.sheet), on: sprite.layer, key: "walk")
        }
        play(route.bread(), on: tray, key: "delivery")
        play(route.occlusion(art), on: mask, key: "crossing")
        moving = true
    }

    func pause() {
        guard moving else { return }
        let offset = clock.pause(at: CACurrentMediaTime())
        for sprite in sprites { sprite.layer.removeAllAnimations() }
        tray.removeAllAnimations()
        mask.removeAllAnimations()
        hold(at: offset)
        moving = false
    }

    private func hold(at offset: TimeInterval) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }
        let index = Int(offset * Double(route.fps)) % route.frames.count
        let frame = route.frames[index]
        // Both feet settle at the ground anchor. The standing drawings
        // share the body facing, including the hair at rest.
        for sprite in sprites {
            let pose = frame[keyPath: sprite.pose]
            sprite.layer.bounds = sprite.sheet.bounds(size: frame.size)
            sprite.layer.position = CGPoint(x: pose.restX ?? frame.x,
                                            y: Delivery.market.height - (pose.restY ?? frame.y))
            sprite.layer.contentsRect = sprite.sheet.rect(pose.rest)
            sprite.layer.transform = CATransform3DMakeScale(frame.facing, 1, 1)
        }
        mask.contents = (route.bridge.enter..<route.bridge.leave).contains(offset) ? art.bridgeMask : art.mask
        tray.opacity = offset >= route.tray.arrives && offset < route.tray.clears ? 1 : 0
    }
}
