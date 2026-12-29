import AppKit
import QuartzCore

/// One composited market overlay, attached above the existing movie player.
@MainActor
final class ResidentLayer {
    let stage = CALayer()
    private let figure = CALayer()
    private let tray = CALayer()
    private let route: Delivery
    private let clock: WalkClock
    private var moving = false

    init(art: DeliveryArt, defaults: UserDefaults?) {
        route = art.route
        clock = WalkClock(duration: art.route.duration, defaults: defaults)
        stage.name = "Stillwick.MarketWalk"
        stage.zPosition = 1
        stage.bounds = CGRect(origin: .zero, size: Delivery.market)
        let mask = CALayer()
        mask.frame = stage.bounds
        mask.contents = art.mask
        stage.mask = mask
        let table = route.tray
        tray.name = "Stillwick.Loaves"
        tray.frame = CGRect(x: table.x, y: Delivery.market.height - table.y - table.height,
                            width: table.width, height: table.height)
        tray.contents = art.loaves
        stage.addSublayer(tray)
        figure.name = "Stillwick.Apprentice"
        figure.contents = art.atlas
        figure.anchorPoint = CGPoint(x: 0.5, y: 1 - route.foot / route.height)
        stage.addSublayer(figure)
        hold(at: clock.position(at: 0))
    }

    func place(in parent: CALayer, above video: CALayer) {
        if stage.superlayer !== parent { parent.insertSublayer(stage, above: video) }
        let size = parent.bounds.size
        let scale = max(size.width / Delivery.market.width, size.height / Delivery.market.height)
        stage.position = CGPoint(x: parent.bounds.midX, y: parent.bounds.midY)
        stage.setAffineTransform(CGAffineTransform(scaleX: scale, y: scale))
    }

    func start() {
        guard !moving else { return }
        let now = CACurrentMediaTime()
        let offset = clock.start(at: now)
        let walk = route.walking(), bread = route.bread()
        let begin = stage.convertTime(now, from: nil)
        let fps = Float(route.fps)
        for animation in [walk, bread] as [CAAnimation] {
            animation.preferredFrameRateRange = CAFrameRateRange(minimum: fps / 2, maximum: fps, preferred: fps)
            animation.beginTime = begin
            animation.timeOffset = offset
        }
        figure.add(walk, forKey: "walk")
        tray.add(bread, forKey: "delivery")
        moving = true
    }

    func pause() {
        guard moving else { return }
        let offset = clock.pause(at: CACurrentMediaTime())
        figure.removeAllAnimations()
        tray.removeAllAnimations()
        hold(at: offset)
        moving = false
    }

    private func hold(at offset: TimeInterval) {
        let index = Int(offset * Double(route.fps)) % route.frames.count
        let f = route.frames[index]
        figure.bounds = route.bounds(f)
        figure.position = route.position(f)
        figure.contentsRect = route.rect(f.rest)
        figure.transform = CATransform3DMakeScale(f.facing, 1, 1)
        tray.opacity = offset >= route.tray.arrives && offset < route.tray.clears ? 1 : 0
    }
}
