import AppKit
import QuartzCore

/// A small, independent layer behind the hands. It can reach past the
/// resident's cropped resting mask without retaining a street-sized mask.
@MainActor
final class FishingStage {
    let stage = CALayer()
    private let rig = CALayer()
    private let rim = CAShapeLayer(), pole = CAShapeLayer()
    private let shade = CAShapeLayer(), line = CAShapeLayer()
    private let cork = CALayer(), trout = CALayer(), ring = CALayer(), wake = CALayer()

    init() {
        stage.name = "Stillwick.Fishing"
        stage.isHidden = true
    }

    private func prepare() {
        stage.addSublayer(rig)
        func stamp(_ layer: CALayer, _ name: String, _ ink: CGImage?, _ w: CGFloat, _ h: CGFloat) {
            layer.contents = ink
            layer.name = name
            layer.bounds = CGRect(x: 0, y: 0, width: w, height: h)
            rig.addSublayer(layer)
        }
        func stroke(_ layer: CAShapeLayer, _ name: String, _ rgb: Int, _ width: CGFloat) {
            layer.name = name
            layer.strokeColor = DayPalette.color(rgb)
            layer.fillColor = nil
            layer.lineWidth = width
            layer.lineCap = .round
            layer.lineJoin = .round
            rig.addSublayer(layer)
        }
        let ripple = FishingInk.ripple()
        stamp(ring, "Ripple", ripple, 96, 20)
        stroke(shade, "Thread", 0x263043, 2.15)
        stroke(line, "Glint", 0xffefd2, 0.96)
        stroke(rim, "Bamboo", 0x281b2b, 4.3)
        stroke(pole, "Varnish", 0xf7b45c, 1.9)
        stamp(cork, "Float", FishingInk.float(), 12, 22)
        stamp(wake, "Wake", ripple, 37, 7)
        stamp(trout, "Trout", FishingInk.fish(), 26, 48)
        cork.anchorPoint = CGPoint(x: 0.5, y: 1)
        trout.anchorPoint = cork.anchorPoint
    }

    func hide() {
        guard !stage.isHidden else { return }
        stage.isHidden = true
        for part in rig.sublayers ?? [] { part.removeAllAnimations() }
    }

    func show(_ cue: NeighbourCue, at tick: Int, moving: Bool, book: SpriteBook) {
        guard cue.page == .river, let grips = book.grips, let clip = book.clips[cue.clip] else {
            hide()
            return
        }
        if rig.superlayer == nil { prepare() }
        stage.isHidden = false
        stage.zPosition = cue.booking.site.lane.z - 0.001
        let foot = cue.frame(at: tick).foot
        rig.position = CGPoint(x: foot.x, y: stage.bounds.height - foot.y)
        rig.setAffineTransform(CGAffineTransform(scaleX: foot.height/200, y: foot.height/200))

        func sample(_ at: Int) -> FishingLine {
            let grip = FishingGrip.sample(cue, at: at, cells: clip.cells, grips: grips)
            return FishingLine(cue, tick: at, grip: grip)
        }

        // Set a real model pose even if the animation never starts.
        for part in rig.sublayers ?? [] { part.removeAllAnimations() }
        let frame = sample(tick)
        rim.path = frame.bamboo
        pole.path = rim.path
        shade.path = frame.silk
        line.path = shade.path
        shade.opacity = Float(frame.lineAlpha * 0.83)
        line.opacity = Float(frame.lineAlpha)
        cork.position = frame.eye
        cork.opacity = line.opacity
        cork.setAffineTransform(CGAffineTransform(rotationAngle: frame.tilt))
        wake.position = frame.water
        wake.opacity = Float(frame.wake)
        trout.position = frame.hook
        trout.opacity = Float(frame.fishAlpha)
        trout.setAffineTransform(CGAffineTransform(rotationAngle: frame.swing))
        ring.position = frame.water
        ring.opacity = Float(sin(.pi * frame.ring))
        let radius = max(0.01, frame.ring)
        ring.setAffineTransform(CGAffineTransform(scaleX: radius, y: radius))
        guard moving else { return }

        // Hand the finite motion to Core Animation once per gesture. Even
        // the moving float uses the saved village time, without a new alarm.
        let start = rig.convertTime(CACurrentMediaTime(), from: nil)
        let count = (cue.end - cue.start + 1) / 2
        let frames = (0...count).map { sample(cue.start + $0 * (cue.end - cue.start) / count) }
        func play(_ layer: CALayer, _ key: String, _ values: [Any]) {
            let animation = CAKeyframeAnimation(keyPath: key)
            animation.values = values
            animation.beginTime = start
            animation.timeOffset = Double(tick-cue.start) / Double(VillageClock.rate)
            animation.duration = Double(cue.end-cue.start) / Double(VillageClock.rate)
            animation.fillMode = .forwards
            animation.isRemovedOnCompletion = false
            animation.preferredFrameRateRange = .init(minimum: 12, maximum: 60, preferred: 30)
            layer.add(animation, forKey: key)
        }
        let cane = frames.map(\.bamboo), thread = frames.map(\.silk)
        for layer in [rim, pole] { play(layer, "path", cane) }
        for layer in [shade, line] { play(layer, "path", thread) }
        if cue.clip != "watch" {
            for layer in [line, shade, cork] {
                play(layer, "opacity", frames.map { $0.lineAlpha * (layer === shade ? 0.83 : 1) })
            }
        }
        play(cork, "position", frames.map { NSValue(point: $0.eye) })
        play(cork, "transform.rotation.z", frames.map(\.tilt))
        let current = frames.map { NSValue(point: $0.water) }
        for layer in [ring, wake] { play(layer, "position", current) }
        play(wake, "opacity", frames.map(\.wake))
        play(ring, "opacity", frames.map { sin(.pi * $0.ring) })
        play(ring, "transform.scale", frames.map { max(0.01, $0.ring) })
        if cue.clip == "haul" && cue.booking.fishing == .landing {
            play(trout, "position", frames.map { NSValue(point: $0.hook) })
            play(trout, "opacity", frames.map(\.fishAlpha))
            play(trout, "transform.rotation.z", frames.map(\.swing))
        }
    }
}
