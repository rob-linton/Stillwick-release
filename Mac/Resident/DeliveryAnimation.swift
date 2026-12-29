import AppKit
import QuartzCore

/// Geometry is authored from the top of the market. The AppKit layer's origin
/// is at the bottom. Keep feet planted as the same artwork recedes in depth.
extension Delivery {
    static let market = CGSize(width: 1584, height: 992)

    func position(_ f: Frame) -> CGPoint { CGPoint(x: f.x, y: Self.market.height - f.y) }

    func bounds(_ f: Frame) -> CGRect {
        CGRect(x: 0, y: 0, width: width * f.size / 160, height: height * f.size / 160)
    }

    func rect(_ index: Int) -> CGRect {
        let w = 1 / CGFloat(columns), h = 1 / CGFloat(rows)
        return CGRect(x: CGFloat(index % columns) * w, y: CGFloat(rows - 1 - index / columns) * h,
                      width: w, height: h)
    }

    /// Let Core Animation interpolate travel and depth. Hold each drawing
    /// and facing until its next change, with no per-frame Swift callback.
    func walking() -> CAAnimationGroup {
        let loop = frames + [frames[0]]
        func keys(_ property: String, _ values: [Any], discrete: Bool = false) -> CAKeyframeAnimation {
            let animation = CAKeyframeAnimation(keyPath: property)
            animation.duration = duration
            animation.values = values
            animation.calculationMode = discrete ? .discrete : .linear
            return animation
        }
        let group = CAAnimationGroup()
        group.duration = duration
        group.animations = [
            keys("position", loop.map { NSValue(point: position($0)) }),
            keys("bounds", loop.map { NSValue(rect: bounds($0)) }),
            keys("contentsRect", frames.map { NSValue(rect: rect($0.cell)) }, discrete: true),
            keys("transform", frames.map { NSValue(caTransform3D: CATransform3DMakeScale($0.facing, 1, 1)) }, discrete: true)
        ]
        group.repeatCount = .infinity
        return group
    }

    func bread() -> CAKeyframeAnimation {
        let animation = CAKeyframeAnimation(keyPath: "opacity")
        animation.duration = duration
        animation.values = [0, 0, 1, 1, 0, 0]
        animation.keyTimes = [0, tray.arrives - 1 / Double(fps), tray.arrives,
                              tray.clears - 0.5, tray.clears, duration].map { NSNumber(value: $0 / duration) }
        animation.repeatCount = .infinity
        return animation
    }
}
