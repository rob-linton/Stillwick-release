import QuartzCore

/// Slow, small movements live on the compositor. The saved tick fixes the
/// exact pose on pause and the phase when joining a second display.
enum DayMotion {
    case fixed, reflection, mist, firefly(Int)

    private var period: Int {
        switch self {
        case .fixed: return 0
        case .reflection: return 193
        case .mist: return 1224
        case .firefly(let index): return 425 + index * 43
        }
    }

    private func sample(_ t: CGFloat, _ scale: CGFloat, _ anchor: CGPoint) -> (CGPoint, Float) {
        let a = t * 2 * .pi
        let x, y, intensity: CGFloat
        switch self {
        case .fixed: return (anchor, 1)
        case .reflection:
            x = 2.2 * sin(a) + 0.65 * sin(3 * a)
            y = cos(2 * a)
            intensity = 0.79 + 0.12 * sin(4 * a) + 0.09 * cos(3 * a)
        case .mist:
            x = 27 * cos(a)
            y = 5 * sin(a)
            intensity = 0.85 + 0.15 * sin(a)
        case .firefly(let index):
            x = 15 * cos(a) + 6 * sin(3 * a + CGFloat(index))
            y = 10 * sin(2 * a) + 4 * cos(3 * a)
            intensity = pow(0.55 + 0.45 * sin(2 * a), 1.8)
        }
        return (CGPoint(x: anchor.x + x * scale, y: anchor.y + y * scale), Float(intensity))
    }

    func place(_ layer: CALayer, around anchor: CGPoint, scale: CGFloat, power: Float,
               ticks: Int, moving: Bool, transition: TimeInterval) {
        if period == 0 {
            if transition > 0 && abs(power - layer.opacity) > 0.02 {
                let fade = CABasicAnimation(keyPath: "opacity")
                fade.fromValue = layer.opacity
                fade.toValue = power
                fade.duration = transition
                layer.add(fade, forKey: "opacity")
            } else {
                layer.removeAnimation(forKey: "opacity")
            }
            layer.position = anchor
            layer.opacity = power
            return
        }
        let offset = (ticks + Int(anchor.x * 11 + anchor.y * 37)) % period
        let pose = sample(CGFloat(offset) / CGFloat(period), scale, anchor)
        layer.position = pose.0
        layer.opacity = power * pose.1
        guard moving else { layer.removeAllAnimations(); return }
        let path = CAKeyframeAnimation(keyPath: "position")
        let pulse = CAKeyframeAnimation(keyPath: "opacity")
        let samples = (0...48).map { sample(CGFloat($0) / 48, scale, anchor) }
        path.values = samples.map { NSValue(point: $0.0) }
        pulse.values = samples.map { $0.1 * power }
        let rate = Double(VillageClock.rate)
        for sequence in [path, pulse] {
            sequence.duration = Double(period) / rate
            sequence.timeOffset = Double(offset) / rate
            sequence.repeatCount = .infinity
            layer.add(sequence, forKey: sequence.keyPath)
        }
    }
}
