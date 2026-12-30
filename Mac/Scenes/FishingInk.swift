import CoreGraphics

/// Small, reusable stamps. All coordinates are measured upwards from
/// the lower left in the same 200-point figure space as the rod grip.
enum FishingInk {
    private static let ink = 0x252337

    /// The silk meets the brass eye at (6, 22). The lacquered body
    /// sits four points below the surface when the line is slack.
    static func float() -> CGImage? {
        stamp(12, 22) { p in
            p.stroke(ink, 3.2, 6, 10, 6, 20)
            p.stroke(0xffb638, 1.6, 6, 12, 6, 19)
            p.dot(ink, 6, 20.3, 1.7)
            p.dot(0xffdf8e, 6, 20.3, 0.84)
            p.move(6, 15.5)
            p.curve(13.3, 11, 11.8, 1, 6, 0.8)
            p.curve(0.2, 1, -1.3, 11, 6, 15.5)
            p.paint(0xbd2732, border: 1.4)
            p.move(6, 14.6)
            p.curve(8.7, 13, 9.4, 7.4, 6, 5)
            p.curve(1.2, 4.5, 0.4, 10, 6, 14.6)
            p.paint(0xff4924)
            p.move(1.35, 8)
            p.arc(6, 6.3, 10.65, 8)
            p.line(10.2, 5)
            p.arc(6, 3.4, 1.8, 5)
            p.paint(0xfff3ce)
            p.stroke(0xffffef, 1.35, 3.5, 10.5, 4.8, 12.4)
        }
    }

    /// A river trout, mouth at (13, 48). The swept tail gives the
    /// silhouette a little kick as the whole drawing turns on the line.
    static func fish() -> CGImage? {
        stamp(26, 48) { p in
            let copper = 0xe37b42
            p.move(14, 11)
            p.arc(20, 9, 24.7, 8.8)
            p.arc(21, 5.8, 19.8, 1)
            p.arc(17, 5, 12, 7.5)
            p.paint(copper, border: 1.3)
            p.stroke(0xffc76a, 1.2, 16, 8.8, 21, 8)
            p.move(5, 33)
            p.arc(0, 31, 1.2, 24.8)
            p.arc(4, 26, 6, 25)
            p.paint(copper, border: 1.2)
            p.move(13, 47.3)
            p.curve(2.7, 44, -2, 24, 13.7, 8)
            p.line(16.1, 9.8)
            p.curve(11.5, 19, 28.7, 36.5, 13, 47.3)
            p.paint(0x285676, border: 1.4)
            p.move(13.4, 46)
            p.curve(6, 41, 3, 25, 14, 10)
            p.curve(13.3, 19, 27, 36, 13.4, 46)
            p.paint(0x48abb3)
            p.move(14, 45)
            p.curve(17, 35, 8, 28, 14.3, 12.2)
            p.curve(13, 20, 27, 36, 14, 45)
            p.paint(0xd9f6db)
            p.move(11.3, 34.8)
            p.arc(8.7, 25, 13.2, 15.8)
            p.arc(10, 26, 13.7, 35)
            p.paint(0xf4b596)
            p.move(8.6, 37.7)
            p.arc(10.2, 34, 14.7, 34.3)
            p.outline(0x24425c, 1)
            p.move(13, 34)
            p.arc(15, 29, 20.6, 28.5)
            p.arc(20.3, 32, 15, 34.3)
            p.paint(copper, border: 1)
            p.dot(0xffe2a7, 12.2, 41, 2.9)
            p.dot(ink, 12.1, 41.3, 2.35)
            p.dot(0xffffff, 12.9, 42, 0.91)
            p.dot(ink, 7.8, 33, 0.86)
            p.dot(ink, 9.4, 30.7, 0.74)
            p.dot(ink, 7.2, 28.1, 0.79)
            p.dot(ink, 8.8, 24.8, 0.72)
            p.stroke(0xbafaff, 1.2, 6.2, 35.2, 7.3, 38.6)
            p.stroke(0xfffbe3, 1.6, 15.3, 23.8, 16.8, 27.1)
        }
    }

    static func ripple() -> CGImage? {
        stamp(96, 20) { p in
            // Let the river colour break through the crest. Offset
            // a darker reflection just under the nearest edge.
            p.move(2, 10)
            p.curve(1, 4.5, 33, 0, 60, 2.5)
            p.move(71, 3)
            p.arc(95, 5, 94, 10)
            p.outline(0x12496d, 2.4, 0.58)
            p.move(14, 15)
            p.curve(-9, 10, 3, 5.8, 28, 4)
            p.move(36, 3.4)
            p.arc(64, 2.1, 82, 6)
            p.move(91, 8.3)
            p.arc(101, 14, 63, 17)
            p.move(53, 17.4)
            p.arc(40, 18, 24, 16.4)
            p.outline(0xbcfff9, 1.7, 0.81)
            p.stroke(0xfffdea, 2.2, 12, 6.8, 19, 5.15)
            p.stroke(0xfffdea, 2, 52, 3.4, 59, 3.5)
            p.stroke(0xfffdea, 1.5, 71, 16.25, 76, 15.7)
        }
    }

    private static func stamp(_ width: Int, _ height: Int, draw: (Pen) -> Void) -> CGImage? {
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let c = CGContext(data: nil, width: width * 3, height: height * 3,
                                bitsPerComponent: 8, bytesPerRow: 0, space: space,
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        c.scaleBy(x: 3, y: 3)
        c.setLineCap(.round)
        c.setLineJoin(.round)
        draw(Pen(c: c))
        return c.makeImage()
    }

    private struct Pen {
        let c: CGContext

        func move(_ x: CGFloat, _ y: CGFloat) { c.move(to: CGPoint(x: x, y: y)) }
        func line(_ x: CGFloat, _ y: CGFloat) { c.addLine(to: CGPoint(x: x, y: y)) }
        func arc(_ a: CGFloat, _ b: CGFloat, _ x: CGFloat, _ y: CGFloat) {
            c.addQuadCurve(to: CGPoint(x: x, y: y), control: CGPoint(x: a, y: b))
        }
        func curve(_ a: CGFloat, _ b: CGFloat, _ d: CGFloat, _ e: CGFloat, _ x: CGFloat, _ y: CGFloat) {
            c.addCurve(to: CGPoint(x: x, y: y), control1: CGPoint(x: a, y: b), control2: CGPoint(x: d, y: e))
        }
        func paint(_ rgb: Int, border: CGFloat = 0) {
            c.closePath()
            c.setFillColor(DayPalette.color(rgb))
            c.setStrokeColor(DayPalette.color(ink))
            c.setLineWidth(border)
            c.drawPath(using: border == 0 ? .fill : .fillStroke)
        }
        func outline(_ rgb: Int, _ width: CGFloat, _ alpha: CGFloat = 1) {
            c.setLineWidth(width)
            c.setStrokeColor(DayPalette.color(rgb, alpha))
            c.strokePath()
        }
        func stroke(_ rgb: Int, _ width: CGFloat, _ x: CGFloat, _ y: CGFloat, _ a: CGFloat, _ b: CGFloat) {
            move(x, y)
            line(a, b)
            outline(rgb, width)
        }
        func dot(_ rgb: Int, _ x: CGFloat, _ y: CGFloat, _ r: CGFloat) {
            c.setFillColor(DayPalette.color(rgb))
            c.fillEllipse(in: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
        }
    }
}
