import AppKit

/// Submit finite keyframes to the compositor. Building the track costs
/// nothing on a quiet wait and no timer samples the movement afterwards.
@MainActor
struct CartTrack {
    let begin, offset, duration: TimeInterval
    let frame: CartMotion
    let poses: [CartMotion]

    init(_ road: CartRoad, range: Range<Int>, tick: Int, layer: CALayer, moving: Bool) {
        let rate = Double(VillageClock.rate)
        begin = layer.convertTime(CACurrentMediaTime(), from: nil)
        offset = Double(tick - range.lowerBound) / rate
        duration = Double(range.count) / rate
        frame = CartMotion(road, at: tick)
        if moving && road.run.action != .wait && road.run.action != .forge {
            let count = (range.count + 2) / 3
            poses = (0...count).map { CartMotion(road, at: range.lowerBound + $0 * range.count / count) }
        } else { poses = [] }
    }

    private func apply<T: Equatable>(_ layer: CALayer, _ key: String, _ map: (CartMotion) -> T,
                                     _ value: (T) -> Any) {
        layer.removeAnimation(forKey: key)
        guard let first = poses.first else { return }
        let values = poses.map(map)
        let initial = map(first)
        guard values.contains(where: { $0 != initial }) else { return }
        animate(layer, key, values.map(value))
    }

    private func animate(_ layer: CALayer, _ key: String, _ values: [Any]) {
        let motion = CAKeyframeAnimation(keyPath: key)
        motion.values = values
        motion.beginTime = begin
        motion.timeOffset = offset
        motion.duration = duration
        motion.fillMode = .forwards
        motion.isRemovedOnCompletion = false
        motion.preferredFrameRateRange = .init(minimum: 12, maximum: 60, preferred: 30)
        layer.add(motion, forKey: key)
    }

    func position(_ layer: CALayer, _ map: (CartMotion) -> CGPoint) {
        layer.position = map(frame)
        apply(layer, "position", map) { NSValue(point: $0) }
    }

    func opacity(_ layer: CALayer, _ map: (CartMotion) -> CGFloat) {
        layer.opacity = Float(map(frame))
        apply(layer, "opacity", map) { NSNumber(value: Double($0)) }
    }

    func spin(_ layer: CALayer, _ map: (CartMotion) -> CGFloat) {
        layer.setAffineTransform(CGAffineTransform(rotationAngle: map(frame)))
        apply(layer, "transform.rotation.z", map) { NSNumber(value: Double($0)) }
    }

    func scale(_ layer: CALayer, _ map: (CartMotion) -> CGFloat) {
        let s = map(frame)
        layer.setAffineTransform(CGAffineTransform(scaleX: s, y: s))
        apply(layer, "transform.scale", map) { NSNumber(value: Double($0)) }
    }

    func flatten(_ layer: CALayer, _ map: (CartMotion) -> CGFloat) {
        layer.setAffineTransform(CGAffineTransform(scaleX: 1, y: map(frame)))
        apply(layer, "transform.scale.y", map) { NSNumber(value: Double($0)) }
    }

    /// Each boiler breath lasts a little longer than one second. Keep
    /// timing anchored to the run even across a pause or mask change.
    func steam(_ layer: CALayer, ordinal: Int, tick: Int) {
        let period = 111
        let local = (tick + ordinal*37) % period
        let phase = CGFloat(local)/CGFloat(period)
        let drift = CGFloat(44 + ordinal*13)
        let start = CGPoint(x: -27, y: 114)
        layer.removeAllAnimations()
        layer.position = CGPoint(x: start.x + phase*drift, y: start.y + 76*phase)
        layer.opacity = Float(phase < 0.23 ? phase*2.45 : (1-phase)*0.73)
        let size = 0.23+phase*1.08
        layer.setAffineTransform(CGAffineTransform(scaleX: size, y: size))
        guard poses.contains(where: { $0.steam > 0 }) else { return }
        func puff(_ key: String, _ values: [Any], _ times: [NSNumber]) {
            let path = CAKeyframeAnimation(keyPath: key)
            path.values = values
            path.keyTimes = times
            path.beginTime = begin
            path.duration = Double(period) / Double(VillageClock.rate)
            path.timeOffset = Double(local) / Double(VillageClock.rate)
            path.repeatDuration = duration - offset + path.timeOffset
            path.preferredFrameRateRange = .init(minimum: 10, maximum: 30, preferred: 24)
            layer.add(path, forKey: key)
        }
        puff("position", [NSValue(point: start), NSValue(point: CGPoint(x: start.x + drift, y: start.y + 76))], [0, 1])
        puff("transform.scale", [0.23, 1.31], [0, 1])
        puff("opacity", [0, 0.56, 0], [0, 0.23, 1])
    }
}
