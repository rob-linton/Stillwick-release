import AppKit
import CoreText

/// The needle shows command time for the latest GPU batch. Each
/// major mark after zero doubles that time, from 8 µs to 1.024 ms.
enum FeedGauge {
    private static let divisions = 8
    static let jade = CGColor(red: 0.57, green: 0.94, blue: 0.83, alpha: 1)
    static let brass = CGColor(red: 0.70, green: 0.43, blue: 0.16, alpha: 1)

    static func fraction(_ microseconds: Int) -> CGFloat {
        guard microseconds > 0 else { return 0 }
        if microseconds < 8 { return CGFloat(microseconds) / 64 }
        return min(1, CGFloat(log2(Double(microseconds) / 4)) / CGFloat(divisions))
    }

    static func gpuText(_ gpu: AIGPUReading?) -> String {
        guard let gpu else { return "GPU idle" }
        return String(format: gpu.microseconds < 1000 ? "GPU %.3f ms" : "GPU %.2f ms",
                      Double(gpu.microseconds) / 1000)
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

    static func languageText(_ reading: LanguageReading) -> String {
        let active = reading.phase == "thinking"
        let name = reading.model + "  ·  "
        guard reading.tenthsPerSecond > 0, active || reading.phase == "ready" else {
            return name + reading.phase
        }
        let rate = String(format: "%.1f", Double(reading.tenthsPerSecond) / 10)
        return name + (active ? "live " : "last ") + rate + " tok/s"
    }

    static func draw(_ reading: AIReading, trace: FeedGPUTrace, movingParts: Bool = true, in pen: CGContext) {
        // Reserve a fourth baseline within the same brass surround. The
        // meter, trace and both cards stay put when the model comes online.
        let expanded = reading.language != nil
        let header = NSMutableAttributedString(attributedString: FeedDrawing.ink(
            "LOCAL AI  ·  ", "AvenirNext-DemiBold", 12, FeedDrawing.gold, tracking: 0.85))
        header.append(FeedDrawing.ink(gpuText(reading.gpu), "AvenirNext-DemiBold", 14, jade))
        line(header, at: expanded ? 61 : 58, in: pen)
        let goal = reading.gpu.map { "Goals in 4 seasons  ·  \($0.goalPercent)% est." } ?? "No GPU forecast yet"
        line(FeedDrawing.ink(goal, "Georgia", expanded ? 13 : 14, FeedDrawing.cream),
             at: expanded ? 45 : 38.5, in: pen)
        line(FeedDrawing.ink(cpuText(reading), "AvenirNext-Medium", expanded ? 13 : 13.5,
                             reading.searching ? jade : FeedDrawing.cream), at: expanded ? 29 : 19, in: pen)
        if let language = reading.language {
            let ink = language.phase == "thinking" ? jade : FeedDrawing.gold
            line(FeedDrawing.ink(languageText(language), "AvenirNext-DemiBold", 13, ink), at: 13, in: pen)
        }
        dial(movingParts ? fraction(reading.gpu?.microseconds ?? 0) : nil, in: pen)
        if let gpu = reading.gpu {
            line(FeedDrawing.ink("#\(gpu.batch)", "AvenirNext-DemiBold", 11, FeedDrawing.gold),
                 at: 15, x: 30, in: pen)
            trace.draw(in: CGRect(x: 45, y: 14, width: 46, height: 10), colour: jade, pen: pen)
        }
    }

    private static func line(_ text: NSAttributedString, at y: CGFloat, x: CGFloat = 188, in pen: CGContext) {
        let line = CTLineCreateWithAttributedString(text)
        let width = CTLineGetTypographicBounds(line, nil, nil, nil)
        let scale = min(1, 181 / width)
        pen.saveGState()
        pen.translateBy(x: x - width * scale / 2, y: y)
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
