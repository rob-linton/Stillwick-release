import CoreGraphics

/// One point per received GPU batch. The sampler can send another CPU
/// update or a new layout with exactly the same GPU result.
struct FeedGPUTrace {
    static let capacity = 12
    private var latest: AIGPUReading?
    private(set) var times = [Int]()

    // Smooth only the dial, in dial coordinates. Two low-pass stages
    // attenuate alternating fast and slow batches without another clock.
    private var trend: CGFloat?
    private(set) var position: CGFloat?

    func dialPosition(for sample: AIGPUReading?) -> CGFloat {
        guard let sample else { return 0 }
        if sample == latest, let position { return position }
        return FeedGauge.fraction(sample.microseconds)
    }

    mutating func receive(_ sample: AIGPUReading?) {
        guard let sample else { self = Self(); return }
        if let latest {
            guard (sample.revision, sample.batch) != (latest.revision, latest.batch) else { return }
            if (sample.revision, sample.batch) < (latest.revision, latest.batch) { self = Self() }
        }
        let raw = FeedGauge.fraction(sample.microseconds)
        let previous = trend ?? raw
        let filtered = previous + (raw - previous) / 3
        trend = filtered
        let origin = position ?? raw
        // A single outlier can move the target by at most half a major mark.
        position = origin + min(0.0625, max(-0.0625, (filtered - origin) / 3))
        latest = sample
        if times.count == Self.capacity { times.removeFirst() }
        times.append(sample.microseconds)
    }

    /// Magnify small changes around the recent range without changing
    /// the main dial's fixed scale. A flat series stays flat.
    func draw(in rect: CGRect, colour: CGColor, pen: CGContext) {
        guard let low = times.min(), let high = times.max() else { return }
        let span = CGFloat(max(4, high - low))
        let centre = CGFloat(high + low) / 2
        let step = rect.width / CGFloat(Self.capacity - 1)
        var point = CGPoint.zero
        pen.saveGState()
        defer { pen.restoreGState() }
        pen.setStrokeColor(colour)
        pen.setLineWidth(1.3)
        pen.setLineJoin(.round)
        for (index, time) in times.enumerated() {
            point.x = rect.maxX - CGFloat(times.count - index - 1) * step
            point.y = rect.midY + (CGFloat(time) - centre) / span * rect.height
            if index == 0 { pen.move(to: point) } else { pen.addLine(to: point) }
        }
        pen.strokePath()
        pen.setFillColor(colour)
        pen.fillEllipse(in: CGRect(x: point.x - 2, y: point.y - 2, width: 4, height: 4))
    }
}
