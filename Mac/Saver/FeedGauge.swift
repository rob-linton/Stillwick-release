import AppKit
import CoreText

/// A brass dial for the companion's last minute of ranking and planning.
/// Each major mark after zero is a decade, from 1 µs to 10 seconds.
enum FeedGauge {
    private static let divisions = 8
    private static let jade = CGColor(red: 0.57, green: 0.94, blue: 0.83, alpha: 1)
    private static let brass = CGColor(red: 0.70, green: 0.43, blue: 0.16, alpha: 1)

    static func fraction(_ microseconds: Int) -> CGFloat {
        guard microseconds > 0 else { return 0 }
        return CGFloat(min(1, (1 + log10(Double(microseconds))) / Double(divisions)))
    }

    static func draw(_ reading: AIReading, in pen: CGContext) {
        let last = reading.lastText
        let waiting = last == nil && reading.busyMicroseconds == 0
        let work = waiting ? "Idle" : reading.busyText + " in 60 s"
        let header = NSMutableAttributedString(attributedString: FeedDrawing.ink(
            "LOCAL AI  ·  ", "AvenirNext-DemiBold", 12, FeedDrawing.gold, tracking: 0.85))
        header.append(FeedDrawing.ink(work, "AvenirNext-DemiBold", 14, jade))
        let prefix = reading.futureCountText.map { $0 + "  ·  " } ?? "Last decision  "
        let detail = last.map { prefix + $0 } ?? "Waiting for a decision"
        line(header, at: 41, in: pen)
        line(FeedDrawing.ink(detail, "Georgia", 15, FeedDrawing.cream), at: 20, in: pen)
        dial(fraction(reading.busyMicroseconds), in: pen)
    }

    private static func line(_ text: NSAttributedString, at y: CGFloat, in pen: CGContext) {
        let line = CTLineCreateWithAttributedString(text)
        let width = CTLineGetTypographicBounds(line, nil, nil, nil)
        let scale = min(1, 181 / width)
        pen.saveGState()
        pen.translateBy(x: 188 - width * scale / 2, y: y)
        pen.scaleBy(x: scale, y: scale)
        pen.textPosition = .zero
        CTLineDraw(line, pen)
        pen.restoreGState()
    }

    private static func dial(_ value: CGFloat, in pen: CGContext) {
        pen.saveGState()
        defer { pen.restoreGState() }
        pen.translateBy(x: 56, y: 20)
        let angle = CGFloat.pi - 0.09 - value * (.pi - 0.18)
        func arc(_ radius: CGFloat, _ width: CGFloat, _ colour: CGColor, to end: CGFloat = 0) {
            pen.addArc(center: .zero, radius: radius, startAngle: .pi, endAngle: end, clockwise: true)
            pen.setLineWidth(width)
            pen.setStrokeColor(colour)
            pen.strokePath()
        }
        pen.addArc(center: .zero, radius: 35, startAngle: .pi, endAngle: 0, clockwise: true)
        pen.setFillColor(red: 0.025, green: 0.21, blue: 0.25, alpha: 1)
        pen.fillPath()
        arc(35, 3.6, brass)
        arc(35.5, 1.4, FeedDrawing.gold)
        if value > 0 { arc(30, 4.5, jade, to: angle) }
        pen.setStrokeColor(FeedDrawing.cream)
        let ticks = divisions * 4
        for i in 0...ticks {
            let major = i.isMultiple(of: 4)
            pen.saveGState()
            pen.rotate(by: 0.09 + CGFloat(i) * (.pi - 0.18) / CGFloat(ticks))
            pen.move(to: CGPoint(x: major ? 21 : 25, y: 0))
            pen.addLine(to: CGPoint(x: 28, y: 0))
            pen.setLineWidth(major ? 1.6 : 0.85)
            pen.strokePath()
            pen.restoreGState()
        }
        pen.setFillColor(FeedDrawing.gold)
        pen.fill(CGRect(x: -37, y: -1.5, width: 74, height: 2))
        pen.rotate(by: angle)
        pen.move(to: CGPoint(x: -6, y: -2.3))
        pen.addLine(to: CGPoint(x: 31, y: 0))
        pen.addLine(to: CGPoint(x: -6, y: 2.3))
        pen.closePath()
        pen.setFillColor(red: 1, green: 0.35, blue: 0.17, alpha: 1)
        pen.setStrokeColor(FeedDrawing.cream)
        pen.setLineWidth(0.65)
        pen.drawPath(using: .fillStroke)
        pen.setFillColor(FeedDrawing.gold)
        pen.fillEllipse(in: CGRect(x: -4.5, y: -4.5, width: 9, height: 9))
        pen.setFillColor(brass)
        pen.fillEllipse(in: CGRect(x: -2, y: -2, width: 4, height: 4))
    }
}
