import AppKit
import CoreText

/// A single small, typeset strip at 2x. Everything, including the inked
/// border and flower, is baked into the same image once per appearance.
enum FeedDrawing {
    static let size = CGSize(width: 300, height: 102)
    static let lineWidth = 258.0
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
        let caption = stamp + "   ·   " + location + "   ·   " + entry.kind.title.uppercased()
        let header = CTLineCreateWithAttributedString(ink(caption, "AvenirNext-DemiBold", 11.5, gold, tracking: 0.85))
        pen.saveGState()
        pen.translateBy(x: 51, y: 72)
        let scale = min(1, 224 / CTLineGetTypographicBounds(header, nil, nil, nil))
        pen.scaleBy(x: scale, y: scale)
        pen.textPosition = .zero
        CTLineDraw(header, pen)
        pen.restoreGState()
        let copy = lines(entry.text)
        var y = CGFloat(34 + 9 * (copy.count - 1))
        for line in copy {
            pen.textPosition = CGPoint(x: 21, y: y)
            CTLineDraw(line, pen)
            y -= 18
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

    /// Three stable baselines allow long names without changing panel height.
    static func lines(_ text: String) -> [CTLine] {
        for pointSize in stride(from: 15, through: 12, by: -1) {
            let copy = ink(text, "Georgia", CGFloat(pointSize), cream)
            let layout = CTTypesetterCreateWithAttributedString(copy)
            var start = 0, output = [CTLine]()
            while start < copy.length && output.count < 3 {
                let count = CTTypesetterSuggestLineBreak(layout, start, lineWidth)
                guard count > 0 else { break }
                if pointSize == 12, output.count == 2, start + count < copy.length {
                    let rest = CTTypesetterCreateLine(layout, CFRange(location: start, length: copy.length - start))
                    let mark = CTLineCreateWithAttributedString(ink("…", "Georgia", 12, cream))
                    output.append(CTLineCreateTruncatedLine(rest, lineWidth, .end, mark) ?? mark)
                    return output
                }
                let part = copy.attributedSubstring(from: NSRange(location: start, length: count))
                let length = part.string.trimmingCharacters(in: .whitespacesAndNewlines).utf16.count
                let range = CFRange(location: start, length: max(1, length))
                output.append(CTTypesetterCreateLine(layout, range))
                start += count
            }
            if start == copy.length { return output }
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
        pen.translateBy(x: 32, y: 76)
        pen.scaleBy(x: 0.53, y: 0.53)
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
