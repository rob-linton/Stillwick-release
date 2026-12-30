import QuartzCore

/// The pose for a static view uses the same piecewise interpolation as the
/// moving layer. Once the hour ends there is no repeating animation.
struct RoomTime {
    let tick: Int
    let moving: Bool

    func layer(_ parent: CALayer, _ art: CGImage?, _ w: CGFloat, _ h: CGFloat,
               _ x: CGFloat, _ y: CGFloat) -> CALayer {
        let layer = CALayer()
        layer.bounds = CGRect(x: 0, y: 0, width: w, height: h)
        layer.position = CGPoint(x: x, y: y)
        layer.contents = art
        parent.addSublayer(layer)
        return layer
    }

    func move(_ layer: CALayer, _ path: String, _ values: [CGFloat], _ times: [Double]) {
        let duration = NeighbourShift.duration
        let phase = Double(tick % duration) / Double(duration)
        let high = times.firstIndex(where: { $0 > phase })!
        let t = CGFloat((phase - times[high-1]) / (times[high] - times[high-1]))
        let pose = values[high-1] + (values[high] - values[high-1]) * t
        layer.setValue(moving ? values.last! : pose, forKeyPath: path)
        guard moving, values.contains(where: { $0 != values[0] }) else { return }
        let run = CAKeyframeAnimation(keyPath: path)
        run.values = values.map { NSNumber(value: Double($0)) }
        run.keyTimes = times.map { NSNumber(value: $0) }
        run.beginTime = layer.convertTime(CACurrentMediaTime(), from: nil)
        run.duration = Double(duration) / Double(VillageClock.rate)
        run.timeOffset = run.duration * phase
        layer.add(run, forKey: path)
    }
}
