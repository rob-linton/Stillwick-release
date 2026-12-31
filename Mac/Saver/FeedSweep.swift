import AppKit

/// Shared geometry for the static gallery and the compositor's two
/// moving parts. Rotate a rigid needle around its brass bearing.
enum FeedDial {
    static let pivot = CGPoint(x: 56, y: 33)
    static let start = CGFloat.pi - 0.09
    static let travel = CGFloat.pi - 0.18
    static let vermilion = CGColor(red: 1, green: 0.35, blue: 0.17, alpha: 1)
    static func angle(_ fraction: CGFloat) -> CGFloat { start - fraction * travel }

    static func needle(at center: CGPoint) -> CGPath {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: center.x - 6, y: center.y - 2.3))
        path.addLine(to: CGPoint(x: center.x + 31, y: center.y))
        path.addLine(to: CGPoint(x: center.x - 6, y: center.y + 2.3))
        path.closeSubpath()
        return path
    }

    static func arc(at center: CGPoint, to fraction: CGFloat) -> CGPath {
        let path = CGMutablePath()
        path.addArc(center: center, radius: 30, startAngle: start, endAngle: angle(fraction), clockwise: true)
        return path
    }
}

/// Core Animation interpolates the two values together. The parent tab
/// replaces its numbers once per reading, with no frame-by-frame painting.
@MainActor
final class FeedSweep {
    // Ease for the full interval between half-second renewals.
    static let duration = 0.50
    private let face = CALayer()
    private let arc = CAShapeLayer()
    private let needle = CAShapeLayer()
    private var target: CGFloat?

    init() {
        let centre = CGPoint(x: 38, y: 38)
        face.bounds = CGRect(x: 0, y: 0, width: 76, height: 76)
        for part in [arc, needle] {
            part.frame = face.bounds
            part.contentsScale = 2
            face.addSublayer(part)
        }
        arc.name = "Stillwick.Arc"
        arc.path = FeedDial.arc(at: centre, to: 1)
        arc.fillColor = nil
        arc.strokeColor = FeedGauge.jade
        arc.lineWidth = 4.5
        needle.name = "Stillwick.Needle"
        needle.path = FeedDial.needle(at: centre)
        needle.fillColor = FeedDial.vermilion
        needle.strokeColor = FeedDrawing.cream
        needle.lineWidth = 0.65
        for (radius, colour) in [(4.5, FeedDrawing.gold), (2.0, FeedGauge.brass)] {
            let pin = CALayer()
            pin.bounds = CGRect(x: 0, y: 0, width: 2 * radius, height: 2 * radius)
            pin.cornerRadius = radius
            pin.position = centre
            pin.backgroundColor = colour
            face.addSublayer(pin)
        }
    }

    func show(_ value: CGFloat, on tab: CALayer, design: CGSize, animate: Bool) {
        let attached = face.superlayer === tab
        if !attached { tab.addSublayer(face) }
        let sx = tab.bounds.width / design.width, sy = tab.bounds.height / design.height
        face.position = CGPoint(x: FeedDial.pivot.x * sx, y: FeedDial.pivot.y * sy)
        face.setAffineTransform(CGAffineTransform(scaleX: sx, y: sy))

        // A CPU-only update must not interrupt a sweep to the same value.
        let moving = attached && animate && !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        if moving && target == value { return }
        let from = arc.presentation()?.strokeEnd ?? target ?? value
        target = value
        arc.strokeEnd = value
        needle.transform = CATransform3DMakeRotation(FeedDial.angle(value), 0, 0, 1)
        guard moving, from != value else {
            arc.removeAllAnimations()
            needle.removeAllAnimations()
            return
        }
        func sweep(_ layer: CALayer, _ key: String, _ begin: CGFloat, _ end: CGFloat) {
            let motion = CABasicAnimation(keyPath: key)
            motion.fromValue = begin
            motion.toValue = end
            motion.duration = Self.duration
            motion.timingFunction = CAMediaTimingFunction(controlPoints: 0.25, 0, 0.75, 1)
            layer.add(motion, forKey: key)
        }
        sweep(arc, "strokeEnd", from, value)
        sweep(needle, "transform.rotation.z", FeedDial.angle(from), FeedDial.angle(value))
    }

    func remove() {
        arc.removeAllAnimations()
        needle.removeAllAnimations()
        face.removeFromSuperlayer()
        target = nil
    }
}
