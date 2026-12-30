import AppKit

/// Small, finite tracks. Set the model value first for a still or a late
/// join. Core Animation interpolates the knots on moving displays.
@MainActor struct PostMotion {
    let stage: CALayer
    let foot: CGPoint
    let sign, unit: CGFloat
    let tick: Int
    let moving: Bool
    private let duration = 560

    func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
        CGPoint(x: foot.x + sign * unit * x, y: foot.y + unit * y)
    }

    @discardableResult
    func put(_ size: CGSize, x: CGFloat, y: CGFloat, paint: (StoryInk) -> Void) -> CALayer {
        let layer = CALayer()
        layer.contents = StoryInk.drawing(size, paint: paint)
        layer.bounds = CGRect(x: 0, y: 0, width: size.width * unit, height: size.height * unit)
        layer.position = point(x,y)
        layer.setAffineTransform(CGAffineTransform(scaleX: sign, y: 1))
        stage.addSublayer(layer)
        return layer
    }

    func animate(_ layer: CALayer, _ key: String, every step: Int = 5, value: (Int) -> Any) {
        layer.setValue(value(tick), forKeyPath: key)
        guard moving else { return }
        let span = CAKeyframeAnimation(keyPath: key)
        span.values = stride(from: 0, through: duration, by: step).map(value)
        span.duration = Double(duration) / Double(VillageClock.rate)
        span.timeOffset = Double(tick) / Double(VillageClock.rate)
        span.beginTime = layer.convertTime(CACurrentMediaTime(), from: nil)
        span.fillMode = .forwards
        span.isRemovedOnCompletion = false
        span.preferredFrameRateRange = CAFrameRateRange(minimum: 12, maximum: 30, preferred: 24)
        layer.add(span, forKey: key)
    }

    func fade() {
        animate(stage, "opacity", every: 40) { min(1, Double(min($0, duration-$0))/40) }
    }

    func raiseFlag() {
        let flag = put(CGSize(width: 26, height: 43), x: 85, y: 91) { p in
            p.line(0,4,0,39,4,p.ink)
            p.line(0,4,0,39,2,p.gold)
            p.shape([(-2,26),(-2,40),(11,39),(8,33),(11,28)],p.cream)
            p.oval(0,4,4,4,p.ink)
            p.oval(0,4,2.9,2.9,p.gold)
        }
        flag.anchorPoint.y = 4/43
        animate(flag, "transform.rotation.z") { t in
            let lift = min(1, max(0, Double(t-280) / 36))
            return -Double(self.sign) * (1.85 * (1-lift) - 0.23*sin(lift * .pi))
        }
    }

    func pendulum() {
        let bob = put(CGSize(width: 24, height: 50), x: 92, y: 75) { p in
            p.line(0,12,0,49,4,0xa36134)
            p.line(0,12,0,49,1.6,p.gold)
            p.oval(0,12,11,11,p.ink)
            p.oval(0,12,10,10,p.gold)
            p.flower(0,12,7,p.cream)
        }
        bob.anchorPoint.y = 1
        animate(bob, "transform.rotation.z") { 0.32*sin(Double($0) * .pi/43) }
    }
}
