import AppKit
import CoreText

/// A single small, typeset strip at 2x. Everything, including the inked
/// border and flower, is baked into the same image once per appearance.
enum FeedDrawing {
    static let size = CGSize(width: 458, height: 96)
    static let gold = CGColor(red: 1, green: 0.83, blue: 0.51, alpha: 1)
    static let cream = CGColor(red: 1, green: 0.962, blue: 0.86, alpha: 1)

    static func paper(_ size: CGSize) -> CGContext? {
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let pen = CGContext(data: nil, width: Int(size.width * 2), height: Int(size.height * 2),
                                  bitsPerComponent: 8, bytesPerRow: 0, space: space,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        pen.scaleBy(x: 2, y: 2)
        border(CGRect(origin: .zero, size: size).insetBy(dx: 3, dy: 3), pen)
        return pen
    }

    static func image(_ entry: Bulletin) -> CGImage? {
        guard let pen = paper(size) else { return nil }
        blossom(pen)
        let time = VillageDate(ticks: entry.tick)
        let stamp = String(format: "%02d:%02d", time.hour, time.minute)
        let location = entry.street?.rawValue.uppercased() ?? "STILLWICK"
        let caption = stamp + "    ·    " + location + "    ·    " + entry.kind.title.uppercased()
        let header = CTLineCreateWithAttributedString(ink(caption, "AvenirNext-DemiBold", 12, gold, tracking: 1.3))
        pen.textPosition = CGPoint(x: 77, y: 63)
        CTLineDraw(header, pen)
        let copy = lines(entry.text)
        var y: CGFloat = copy.count == 1 ? 29 : 38
        for line in copy {
            pen.textPosition = CGPoint(x: 76, y: y)
            CTLineDraw(line, pen)
            y -= 20
        }
        return pen.makeImage()
    }

    static func ink(_ words: String, _ face: String, _ size: CGFloat, _ colour: CGColor,
                    tracking: CGFloat = 0) -> NSAttributedString {
        NSAttributedString(string: words, attributes: [
            .font: CTFontCreateWithName(face as CFString, size, nil),
            .foregroundColor: colour,
            .kern: tracking
        ])
    }

    /// Wrap at a word and keep both lines inside the gold rule. Allow
    /// longer names to use slightly smaller type before resorting to an ellipsis.
    static func lines(_ text: String) -> [CTLine] {
        let width = 355.0
        for size in stride(from: 17, through: 13, by: -1) {
            let copy = ink(text, "Georgia", CGFloat(size), cream)
            let layout = CTTypesetterCreateWithAttributedString(copy)
            let count = CTTypesetterSuggestLineBreak(layout, 0, width)
            let first = CTTypesetterCreateLine(layout, CFRange(location: 0, length: count))
            if count == copy.length { return [first] }
            let second = CTTypesetterCreateLine(layout, CFRange(location: count, length: copy.length - count))
            if CTLineGetTypographicBounds(second, nil, nil, nil) <= width { return [first, second] }
            if size == 13 {
                let ellipsis = CTLineCreateWithAttributedString(ink("…", "Georgia", 13, cream))
                return [first, CTLineCreateTruncatedLine(second, width, .end, ellipsis) ?? ellipsis]
            }
        }
        return []
    }

    private static func border(_ rect: CGRect, _ pen: CGContext) {
        pen.saveGState()
        pen.setShadow(offset: CGSize(width: 0, height: -1), blur: 2)
        pen.setFillColor(red: 0.048, green: 0.107, blue: 0.202, alpha: 0.91)
        pen.addPath(CGPath(roundedRect: rect, cornerWidth: 10, cornerHeight: 10, transform: nil))
        pen.fillPath()
        pen.restoreGState()
        pen.setStrokeColor(gold)
        pen.setLineWidth(0.85)
        pen.addPath(CGPath(roundedRect: rect.insetBy(dx: 3, dy: 3), cornerWidth: 7, cornerHeight: 7, transform: nil))
        pen.strokePath()
        pen.setFillColor(gold)
        for x in [15.0, rect.maxX - 12] {
            for y in [15.0, rect.maxY - 12] {
                pen.saveGState()
                pen.translateBy(x: x, y: y)
                pen.rotate(by: .pi / 4)
                pen.fill(CGRect(x: -1.6, y: -1.6, width: 3.2, height: 3.2))
                pen.restoreGState()
            }
        }
    }

    private static func blossom(_ pen: CGContext) {
        pen.saveGState()
        defer { pen.restoreGState() }
        pen.translateBy(x: 42, y: 48)
        pen.setLineWidth(0.65)
        pen.setStrokeColor(gold)
        pen.strokeEllipse(in: CGRect(x: -22, y: -22, width: 44, height: 44))
        pen.setFillColor(gold)
        for _ in 0..<5 {
            pen.move(to: CGPoint(x: 0, y: 2))
            pen.addCurve(to: CGPoint(x: -2, y: 17), control1: CGPoint(x: -8, y: 7), control2: CGPoint(x: -9, y: 15))
            pen.addLine(to: CGPoint(x: 0, y: 14))
            pen.addLine(to: CGPoint(x: 2, y: 17))
            pen.addCurve(to: CGPoint(x: 0, y: 2), control1: CGPoint(x: 9, y: 15), control2: CGPoint(x: 8, y: 7))
            pen.fillPath()
            pen.fillEllipse(in: CGRect(x: 7, y: 10, width: 2, height: 2))
            pen.rotate(by: 2 * .pi / 5)
        }
        pen.setFillColor(red: 0.76, green: 0.26, blue: 0.16, alpha: 1)
        pen.fillEllipse(in: CGRect(x: -4, y: -4, width: 8, height: 8))
        pen.setFillColor(cream)
        pen.fillEllipse(in: CGRect(x: -1.5, y: -1.5, width: 3, height: 3))
    }
}
