import AppKit
import QuartzCore

/// One finite group per action. Held drawings cost no periodic callbacks.
@MainActor
final class GestureLayer {
    let stage = CALayer()
    let sprite = CALayer()
    let book: SpriteBook
    private var last: (Gesture, Int)?

    init(_ name: String, _ book: SpriteBook, z: CGFloat) {
        self.book = book
        stage.zPosition = z
        stage.name = "Stillwick." + name
        sprite.name = stage.name! + ".Drawing"
        sprite.contents = book.image
        sprite.anchorPoint = book.sheet.anchor
        sprite.bounds = book.sheet.bounds(size: 160)
        stage.addSublayer(sprite)
    }

    func hide() {
        last = nil
        sprite.removeAllAnimations()
        sprite.contents = nil
    }

    func show(_ gesture: Gesture, at tick: Int, cycle: Int, moving: Bool, page: MotionAtlas.Sheet? = nil) {
        if moving, let last, last.0 == gesture, last.1 == cycle { return }
        last = moving ? (gesture, cycle) : nil
        sprite.removeAllAnimations()
        let sample = book.sample(gesture, at: tick)
        func rect(_ cell: Int) -> CGRect { page?.rects[cell] ?? book.sheet.rect(cell) }
        sprite.contents = page?.image ?? book.image
        sprite.contentsRect = rect(sample.cell)
        sprite.setAffineTransform(CGAffineTransform(scaleX: sample.facing, y: 1))
        sprite.position = CGPoint(x: sample.x, y: Delivery.market.height - book.origin.y)
        guard moving else { return }
        let clip = book.clips[gesture.clip]!
        let length = Double(gesture.length) / Double(VillageClock.rate)
        let start = stage.convertTime(CACurrentMediaTime(), from: nil)
        func play(_ animation: CAAnimation, _ key: String) {
            animation.beginTime = start
            animation.timeOffset = Double(tick - gesture.start) / Double(VillageClock.rate)
            animation.duration = length
            animation.isRemovedOnCompletion = false
            animation.fillMode = .forwards
            animation.preferredFrameRateRange = CAFrameRateRange(minimum: 12, maximum: 30, preferred: 24)
            sprite.add(animation, forKey: key)
        }
        if clip.cells.count > 1 {
            let frames = CAKeyframeAnimation(keyPath: "contentsRect")
            let count = Int((length * Double(clip.fps)).rounded(.up))
            frames.values = (0..<count).map { NSValue(rect: rect(clip.cells[$0 % clip.cells.count])) }
            frames.calculationMode = .discrete
            play(frames, "gesture")
        }
        if gesture.distance != 0 {
            let move = CABasicAnimation(keyPath: "position.x")
            move.fromValue = gesture.x
            move.toValue = gesture.x + gesture.distance
            play(move, "travel")
        }
    }
}
