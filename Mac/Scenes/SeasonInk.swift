import CoreGraphics

/// Small shared, transparent stamps at two pixels per illustration point.
enum SeasonInk {
    static func draw(_ season: VillageSeason, variant: Int) -> CGImage? {
        guard let pen = CGContext(data: nil, width: 48, height: 48, bitsPerComponent: 8, bytesPerRow: 0,
                                  space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        pen.translateBy(x: 24, y: 24)
        pen.scaleBy(x: 2, y: 2)
        func color(_ rgb: Int, _ alpha: CGFloat = 1) { pen.setFillColor(DayPalette.color(rgb, alpha)) }
        func oval(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) {
            pen.fillEllipse(in: CGRect(x: x - w/2, y: y - h/2, width: w, height: h))
        }
        switch season {
        case .spring:
            color([0xffe8ea, 0xffb4c6, 0xfff7f1][variant])
            pen.move(to: CGPoint(x: -6, y: -3))
            pen.addCurve(to: CGPoint(x: 7, y: 4), control1: CGPoint(x: -7, y: 4), control2: CGPoint(x: 4, y: 8))
            pen.addLine(to: CGPoint(x: 5, y: 2))
            pen.addLine(to: CGPoint(x: 8, y: 2))
            pen.addQuadCurve(to: CGPoint(x: -6, y: -3), control: CGPoint(x: 6, y: -5))
            pen.setStrokeColor(DayPalette.color(0xb94363, 0.65))
            pen.setLineWidth(0.7)
            pen.drawPath(using: .fillStroke)
            color(0xf57089, 0.55)
            oval(-3, -1.6, 5, 1.6)
        case .summer:
            for _ in 0..<2 {
                color(0x422b38)
                oval(-5, 3, 10, 9)
                oval(-4, -3, 7, 7)
                color([0xffb332, 0xffef9c, 0x7edced][variant])
                oval(-4, 2.5, 7, 6)
                oval(-3.6, -3.2, 5, 4.5)
                color(0xfff8da)
                oval(-8, 4.2, 1.8, 1.8)
                pen.scaleBy(x: -1, y: 1)
            }
            color(0x422b38)
            oval(0, 0, 1.7, 10)
        case .autumn:
            let half: [CGPoint] = [.init(x: 0, y: 10), .init(x: 2, y: 4), .init(x: 5, y: 6),
                                   .init(x: 4, y: 1), .init(x: 9, y: 3), .init(x: 7, y: -2),
                                   .init(x: 9, y: -3), .init(x: 2, y: -5), .init(x: 0, y: -4)]
            pen.setStrokeColor(DayPalette.color(0x973519))
            pen.setLineWidth(0.7)
            color([0xffad22, 0xef5521, 0xd94219][variant])
            pen.addLines(between: half + half.reversed().map { CGPoint(x: -$0.x, y: $0.y) })
            pen.drawPath(using: .fillStroke)
            pen.setStrokeColor(DayPalette.color(0xffd360))
            for end in [CGPoint(x: 0, y: 8), CGPoint(x: 6, y: 1), CGPoint(x: -6, y: 1)] {
                pen.move(to: CGPoint(x: 0, y: -4))
                pen.addLine(to: end)
            }
            pen.move(to: CGPoint(x: 0, y: -4))
            pen.addQuadCurve(to: CGPoint(x: -2, y: -9), control: CGPoint(x: 0, y: -7))
            pen.strokePath()
        case .winter:
            let r = CGFloat(variant + 2)
            color(0xd8f3ff, 0.23)
            oval(0, 0, 2.6*r, 2.6*r)
            color(0xeaf7ff, 0.6)
            oval(0, 0, 1.9*r, 1.9*r)
            color(0xffffff)
            oval(0.2, 0.2, r, r)
        }
        return pen.makeImage()
    }
}
