import CoreGraphics

/// One point per received GPU batch. The sampler can send another CPU
/// update or a new layout with exactly the same GPU result.
struct FeedGPUTrace {
    static let capacity = 12
    private var latest: AIGPUReading?
    private(set) var times = [Int]()

    mutating func receive(_ sample: AIGPUReading?) {
        guard let sample else { self = Self(); return }
        if let latest {
            guard (sample.revision, sample.batch) != (latest.revision, latest.batch) else { return }
            if (sample.revision, sample.batch) < (latest.revision, latest.batch) { times.removeAll() }
        }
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
