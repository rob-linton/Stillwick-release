import AppKit
import CoreText

/// The needle follows a smoothed trend in GPU batch time. Each
/// major mark after zero doubles that time, from 8 µs to 1.024 ms.
enum FeedGauge {
    static let activityHeight: CGFloat = 40
    private static let divisions = 8
    static let jade = CGColor(red: 0.57, green: 0.94, blue: 0.83, alpha: 1)
    static let brass = CGColor(red: 0.70, green: 0.43, blue: 0.16, alpha: 1)

    static func fraction(_ microseconds: Int) -> CGFloat {
        guard microseconds > 0 else { return 0 }
        if microseconds < 8 { return CGFloat(microseconds) / 64 }
        return min(1, CGFloat(log2(Double(microseconds) / 4)) / CGFloat(divisions))
    }

    static func gpuText(_ gpu: AIGPUReading?) -> String {
        guard let gpu else { return "GPU batch  ·  —" }
        return String(format: gpu.microseconds < 1000 ? "GPU batch  ·  %.3f ms" : "GPU batch  ·  %.2f ms",
                      Double(gpu.microseconds) / 1000)
    }

    /// One measured stress grid per policy path. Reuse across horizons
    /// doesn't multiply the case count, and the dial times a separate job.
    static func policyText(_ reading: AIReading) -> String? {
        guard let count = reading.cognition?.comparisons else { return nil }
        return "Last policy · \(count.formatted()) cases"
    }

    static func researchText(_ progress: ResearchProgress?) -> String? {
        guard let progress else { return nil }
        let records = progress.records == 1 ? "1 review" : "\(progress.records) reviews"
        return progress.days > 0 ? "\(progress.days) days  ·  " + records : "History  ·  " + records
    }

    static func cpuText(_ reading: AIReading) -> String {
        if reading.searching {
            let count = reading.liveFutures
            if count == 0 { return "CPU searching…" }
            return count == 1 ? "CPU  1 future so far" : "CPU  \(count) futures so far"
        }
        guard let time = reading.lastText else { return "CPU idle" }
        if reading.language != nil {
            guard let count = reading.futureCountText else { return "Last decision  ·  " + time }
            return "Plan  " + count + "  ·  " + time
        }
        return "CPU  " + (reading.futureCountText ?? "last decision") + "  ·  " + time
    }

    static func draw(_ reading: AIReading, trace: FeedGPUTrace, movingParts: Bool = true, in pen: CGContext) {
        let model = FeedModel(reading)
        pen.saveGState()
        if let sample = reading.cognition {
            activity(CognitionDisplay(sample, live: model.live), label: sample.research?.phase ?? sample.task?.displayName, live: model.live, in: pen)
            pen.translateBy(x: 0, y: FeedGauge.activityHeight)
        }
        modelHeader(model, in: pen)
        pen.restoreGState()
        pen.setFillColor(FeedDrawing.gold.copy(alpha: 0.4)!)
        pen.fill(CGRect(x: 18, y: 72, width: 264, height: 0.5))
        let policy = policyText(reading)
        let compact = policy != nil
        line(FeedDrawing.ink(gpuText(reading.gpu), "AvenirNext-DemiBold", compact ? 13.5 : 15, jade),
             at: compact ? 59 : 54, in: pen)
        let goal = reading.gpu.map { "Goals in 4 seasons  ·  \($0.goalPercent)% est." } ?? "No personal outlook yet"
        let context = researchText(reading.cognition?.research) ?? goal
        line(FeedDrawing.ink(context, "Georgia", compact ? 12.5 : 14, FeedDrawing.cream),
             at: compact ? 44 : 35, in: pen)
        if let policy {
            line(FeedDrawing.ink(policy, "AvenirNext-DemiBold", 12.5, FeedDrawing.gold), at: 29, in: pen)
        }
        line(FeedDrawing.ink(cpuText(reading), "AvenirNext-Medium", compact ? 12.5 : 13.5,
                             reading.searching ? jade : FeedDrawing.cream), at: compact ? 14 : 16, in: pen)
        dial(movingParts ? trace.dialPosition(for: reading.gpu) : nil, in: pen)
        if let gpu = reading.gpu {
            line(FeedDrawing.ink("#\(gpu.batch)", "AvenirNext-DemiBold", 11, FeedDrawing.gold),
                 at: 15, x: 30, in: pen)
            trace.draw(in: CGRect(x: 45, y: 14, width: 46, height: 10), colour: jade, pen: pen)
        }
    }

    private static func modelHeader(_ model: FeedModel, in pen: CGContext) {
        let accent = model.live ? jade : FeedDrawing.gold
        let rate = model.speed ?? (model.live ? "Reading…" : nil)
        let name = FeedDrawing.ink(model.name, "AvenirNext-DemiBold", 16, FeedDrawing.cream)
        line(name, at: 100, x: 22, limit: 118, anchor: 0, in: pen)
        let badge = FeedDrawing.ink(model.status, "AvenirNext-Bold", 10.5, accent, tracking: 0.8)
        let width = ceil(CTLineGetTypographicBounds(CTLineCreateWithAttributedString(badge), nil, nil, nil)) + 16
        let centre = rate == nil ? 278 - width / 2 : 155
        let capsule = CGRect(x: centre - width / 2, y: 96, width: width, height: 18)
        pen.saveGState()
        pen.setFillColor(accent.copy(alpha: 0.14)!)
        pen.addPath(CGPath(roundedRect: capsule, cornerWidth: 9, cornerHeight: 9, transform: nil))
        pen.fillPath()
        line(badge, at: 101, x: centre, in: pen)
        if let rate {
            line(FeedDrawing.ink(rate, "AvenirNext-DemiBold", 15.5, accent),
                 at: 100, x: 278, limit: 88, anchor: 1, in: pen)
        }
        line(FeedDrawing.ink(model.details, "AvenirNext-Medium", 13.5, FeedDrawing.cream),
             at: 79, x: 150, limit: 266, in: pen)
        pen.restoreGState()
    }

    private static func activity(_ summary: CognitionDisplay, label: String?, live: Bool, in pen: CGContext) {
        let accent = live ? jade : FeedDrawing.gold
        let title = label.map { $0 + (live ? " · " + summary.focus : "") } ?? summary.focus
        let focus = FeedDrawing.ink(title, "AvenirNext-DemiBold", 14, accent)
        let words = CTLineCreateWithAttributedString(focus)
        let clipped = CTLineCreateTruncatedLine(words, 300, .end, CTLineCreateWithAttributedString(
            FeedDrawing.ink("…", "AvenirNext-DemiBold", 14, accent))) ?? words
        line(clipped, at: 99, x: 150, limit: 266, anchor: 0.5, in: pen)
        let stats = NSMutableAttributedString(attributedString: FeedDrawing.ink(
            summary.count + " · ", "AvenirNext-Medium", 13, FeedDrawing.cream))
        stats.append(FeedDrawing.ink(summary.activity, "AvenirNext-DemiBold", 13, jade))
        line(stats, at: 80, x: 150, limit: 266, in: pen)
    }

    private static func line(_ text: NSAttributedString, at y: CGFloat, x: CGFloat = 188,
                             limit: CGFloat = 181, anchor: CGFloat = 0.5, in pen: CGContext) {
        line(CTLineCreateWithAttributedString(text), at: y, x: x, limit: limit, anchor: anchor, in: pen)
    }

    private static func line(_ line: CTLine, at y: CGFloat, x: CGFloat,
                             limit: CGFloat, anchor: CGFloat, in pen: CGContext) {
        let width = CTLineGetTypographicBounds(line, nil, nil, nil)
        guard width > 0 else { return }
        let scale = min(1, limit / width)
        pen.saveGState()
        pen.translateBy(x: x - width * scale * anchor, y: y)
        pen.scaleBy(x: scale, y: scale)
        pen.textPosition = .zero
        CTLineDraw(line, pen)
        pen.restoreGState()
    }

    private static func dial(_ value: CGFloat?, in pen: CGContext) {
        pen.saveGState()
        defer { pen.restoreGState() }
        pen.translateBy(x: FeedDial.pivot.x, y: FeedDial.pivot.y)
        func arc(_ radius: CGFloat, _ width: CGFloat, _ colour: CGColor) {
            pen.addArc(center: .zero, radius: radius, startAngle: .pi, endAngle: 0, clockwise: true)
            pen.setLineWidth(width)
            pen.setStrokeColor(colour)
            pen.strokePath()
        }
        pen.addArc(center: .zero, radius: 35, startAngle: .pi, endAngle: 0, clockwise: true)
        pen.setFillColor(red: 0.025, green: 0.21, blue: 0.25, alpha: 1)
        pen.fillPath()
        arc(35, 3.6, brass)
        arc(35.5, 1.4, FeedDrawing.gold)
        pen.setStrokeColor(FeedDrawing.cream)
        let ticks = divisions * 4
        for i in 0...ticks {
            let major = i.isMultiple(of: 4)
            pen.saveGState()
            pen.rotate(by: FeedDial.angle(1) + CGFloat(i) * FeedDial.travel / CGFloat(ticks))
            pen.move(to: CGPoint(x: major ? 21 : 25, y: 0))
            pen.addLine(to: CGPoint(x: 28, y: 0))
            pen.setLineWidth(major ? 1.6 : 0.85)
            pen.strokePath()
            pen.restoreGState()
        }
        pen.setFillColor(FeedDrawing.gold)
        pen.fill(CGRect(x: -37, y: -1.5, width: 74, height: 2))
        guard let value else { return }
        if value > 0 {
            pen.addPath(FeedDial.arc(at: .zero, to: value))
            pen.setLineWidth(4.5)
            pen.setStrokeColor(jade)
            pen.strokePath()
        }
        pen.rotate(by: FeedDial.angle(value))
        pen.addPath(FeedDial.needle(at: .zero))
        pen.setFillColor(FeedDial.vermilion)
        pen.setStrokeColor(FeedDrawing.cream)
        pen.setLineWidth(0.65)
        pen.drawPath(using: .fillStroke)
        pen.setFillColor(FeedDrawing.gold)
        pen.fillEllipse(in: CGRect(x: -4.5, y: -4.5, width: 9, height: 9))
        pen.setFillColor(brass)
        pen.fillEllipse(in: CGRect(x: -2, y: -2, width: 4, height: 4))
    }
}
