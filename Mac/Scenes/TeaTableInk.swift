import CoreGraphics

/// Ground-centred like the two guests. The counter is 82 points across.
/// At a guest spacing of 150, the cup bases meet the saucers at ±35.
enum TeaTableInk {
    static let width: CGFloat = 96
    static let height: CGFloat = 124

    static func image() -> CGImage? {
        let density: CGFloat = 3
        guard let c = CGContext(data: nil, width: Int(width * density), height: Int(height * density),
            bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        c.scaleBy(x: density, y: density)
        c.translateBy(x: width / 2, y: 0)
        c.setLineJoin(.round)
        c.setLineCap(.round)
        let brush = Brush(c: c)
        brush.pedestal()
        brush.service()
        brush.teapot()
        return c.makeImage()
    }

    private struct Brush {
        let c: CGContext
        let ink = 0x2a1b2c, light = 0xfff2b3
        let wood = [0xd48347, 0x984027, 0x672b2c, 0x421d2a]
        let gold = [0xffdd71, 0xffb843, 0xb45222]
        let jade = [0xb2ead0, 0x349c8f, 0x12646a, 0x15324b]

        func color(_ rgb: Int) -> CGColor {
            CGColor(srgbRed: CGFloat(rgb >> 16) / 255, green: CGFloat((rgb >> 8) & 255) / 255,
                    blue: CGFloat(rgb & 255) / 255, alpha: 1)
        }

        func paint(_ path: CGPath, _ ramp: [Int], border: CGFloat = 1.1) {
            let box = path.boundingBoxOfPath
            c.saveGState()
            c.addPath(path)
            c.clip()
            if let wash = CGGradient(colorsSpace: nil, colors: ramp.map(color) as CFArray, locations: nil) {
                c.drawLinearGradient(wash, start: CGPoint(x: box.minX, y: box.maxY),
                                     end: CGPoint(x: box.maxX, y: box.minY), options: [])
            }
            c.restoreGState()
            if border > 0 {
                c.setLineWidth(border)
                c.setStrokeColor(color(ink))
                c.addPath(path)
                c.strokePath()
            }
        }

        func bar(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ ramp: [Int]) {
            let r = min(2, h / 2)
            paint(CGPath(roundedRect: CGRect(x: x - w / 2, y: y, width: w, height: h),
                         cornerWidth: r, cornerHeight: r, transform: nil), ramp)
        }

        func dot(_ x: CGFloat, _ y: CGFloat, _ rx: CGFloat, _ ry: CGFloat, _ tone: Int) {
            c.setFillColor(color(tone))
            c.fillEllipse(in: CGRect(x: x - rx, y: y - ry, width: rx * 2, height: ry * 2))
        }

        func curve(_ path: CGPath, _ tone: Int, _ size: CGFloat) {
            c.setStrokeColor(color(tone))
            c.setLineWidth(size)
            c.addPath(path)
            c.strokePath()
        }

        func flower(_ x: CGFloat, _ y: CGFloat, _ size: CGFloat, _ tone: Int) {
            c.saveGState()
            c.translateBy(x: x, y: y)
            c.scaleBy(x: size, y: size)
            for _ in 0..<5 {
                dot(0, 0.56, 0.31, 0.54, tone)
                c.rotate(by: 2 * .pi / 5)
            }
            dot(0, 0, 0.27, 0.27, 0xffb332)
            c.restoreGState()
        }

        func pedestal() {
            // Splayed feet and open brackets leave the paving visible.
            for side: CGFloat in [-1, 1] {
                c.saveGState()
                c.scaleBy(x: side, y: 1)
                let foot = CGMutablePath()
                foot.move(to: CGPoint(x: -2, y: 4))
                foot.addLine(to: CGPoint(x: 25, y: 4))
                foot.addQuadCurve(to: CGPoint(x: 22, y: 11), control: CGPoint(x: 29, y: 10))
                foot.addQuadCurve(to: CGPoint(x: 5, y: 22), control: CGPoint(x: 10, y: 11))
                foot.addLine(to: CGPoint(x: -2, y: 22))
                paint(foot, wood)
                bar(21, 0.6, 12, 5, wood)
                bar(21, 4, 12.5, 2.7, gold)
                let brace = CGMutablePath()
                brace.move(to: CGPoint(x: 6, y: 42))
                brace.addCurve(to: CGPoint(x: 32, y: 66), control1: CGPoint(x: 23, y: 43),
                               control2: CGPoint(x: 17, y: 62))
                curve(brace, ink, 7)
                curve(brace, 0xa84828, 4.9)
                curve(brace, 0xe88c41, 1.2)
                c.restoreGState()
            }
            bar(0, 9, 18, 10, wood)
            bar(0, 17, 15, 50, wood)
            bar(0, 24, 10, 23, jade)
            flower(0, 35.5, 3.6, light)
            for y: CGFloat in [17, 22, 46, 52] { bar(0, y, 18, 3.2, gold) }
            bar(0, 55, 30, 8, wood)
            bar(0, 61, 68, 10, wood)
            for x: CGFloat in [-27, -16, 16, 27] {
                dot(x, 65, 1.8, 1.8, ink)
                dot(x, 65.4, 1.25, 1.25, 0xffbd4b)
            }
            bar(0, 57, 17, 12, jade)
            flower(0, 62.7, 4.1, light)
            bar(0, 68, 79, 6.5, wood)
            bar(0, 73, 82, 5, [0xffc379, 0xf79844, 0xac492b])
            bar(0, 68, 77, 2.1, gold)
        }

        func service() {
            for x: CGFloat in [-35, 35] {
                dot(x, 77.7, 9.6, 2.5, ink)
                dot(x, 78, 9, 1.9, 0xfff6de)
                dot(x, 78.3, 7.4, 1.2, 0x287883)
                dot(x, 78.4, 6.3, 0.85, 0xffe9c5)
            }
            bar(0, 77, 48, 3.6, [0xef6941, 0xb42b2b, 0x651b32])
            dot(0, 80.5, 24, 1.25, 0xffbd4c)
            // A folded leaf beneath the cherry blossom sweet.
            let leaf = CGMutablePath()
            leaf.move(to: CGPoint(x: 10, y: 81))
            leaf.addQuadCurve(to: CGPoint(x: 24, y: 87), control: CGPoint(x: 13, y: 89))
            leaf.addQuadCurve(to: CGPoint(x: 10, y: 81), control: CGPoint(x: 23, y: 79))
            paint(leaf, [0xbbd874, 0x318765], border: 0.8)
            dot(15, 84, 6, 4.65, ink)
            dot(15, 84.3, 5.25, 4.1, 0xf28c84)
            dot(14.4, 85.3, 4.4, 3.2, 0xffcfb6)
            flower(15.5, 86.2, 2.3, 0xd54a5b)
        }

        func teapot() {
            c.saveGState()
            c.translateBy(x: -3, y: 81)
            let handle = CGMutablePath()
            handle.move(to: CGPoint(x: -10, y: 12))
            handle.addCurve(to: CGPoint(x: 10, y: 12), control1: CGPoint(x: -18, y: 42),
                            control2: CGPoint(x: 18, y: 42))
            curve(handle, ink, 4.8)
            curve(handle, 0xb86630, 2.9)
            curve(handle, 0xffc962, 1.1)
            for x: CGFloat in [-12, 12] {
                bar(x, 19, 5, 3.4, gold)
                bar(x, 15, 5, 3.6, wood)
            }
            let spout = CGMutablePath()
            spout.move(to: CGPoint(x: -9, y: 5))
            spout.addCurve(to: CGPoint(x: -21, y: 19), control1: CGPoint(x: -17, y: 5),
                           control2: CGPoint(x: -16, y: 15))
            spout.addLine(to: CGPoint(x: -16, y: 19))
            spout.addQuadCurve(to: CGPoint(x: -7, y: 13), control: CGPoint(x: -13, y: 13))
            paint(spout, jade)
            bar(-19, 18, 6.4, 2.5, gold)
            bar(0, 0, 14, 4, jade)
            paint(CGPath(ellipseIn: CGRect(x: -13, y: 1, width: 26, height: 18), transform: nil), jade)
            dot(-7, 12, 2.6, 2, 0xbfefd4)
            dot(-9, 9, 1, 1, light)
            flower(1.5, 9, 4.4, light)
            flower(6, 6.5, 1.9, 0xffbd69)
            dot(0, 18, 9.4, 3.5, ink)
            dot(0, 18.3, 8.6, 2.9, 0x47b399)
            bar(0, 16, 21, 2.4, gold)
            bar(0, 20, 6, 4, gold)
            dot(-1, 23, 1, 0.65, light)
            c.restoreGState()
        }
    }
}
