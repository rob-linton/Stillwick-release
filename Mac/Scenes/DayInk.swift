import CoreGraphics

/// Local stamps, generated once per shape. Only a small radial falloff is
/// stretched. Hard-edged leaded panes and lamp shades are drawn at 2x.
enum DayInk: Hashable {
    case bloom(Int)
    case paper, glass, insect
    case window(Int, Int, Int, Int, Int)
    case glints(Int)
    case stars

    func image() -> CGImage? {
        let width: Int, height: Int
        switch self {
        case .window(let w, let h, _, _, _): width = w * 2; height = h * 2
        case .glints: width = 80; height = 152
        case .paper: width = 120; height = 128
        case .glass: width = 48; height = 48
        case .insect: width = 24; height = 24
        case .stars: width = 232; height = 104
        case .bloom: width = 76; height = 76
        }
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let pen = CGContext(data: nil, width: width, height: height,
                                  bitsPerComponent: 8, bytesPerRow: 0, space: space,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { return nil }
        let w = CGFloat(width), h = CGFloat(height)
        pen.translateBy(x: 0, y: h)
        pen.scaleBy(x: 1, y: -1)
        let color = DayPalette.color
        func glow(_ colors: [CGColor], locations: [CGFloat]) {
            guard let gradient = CGGradient(colorsSpace: space, colors: colors as CFArray,
                                             locations: locations) else { return }
            pen.saveGState()
            pen.scaleBy(x: w, y: h)
            let origin = CGPoint(x: 0.5, y: 0.5)
            pen.drawRadialGradient(gradient, startCenter: origin, startRadius: 0,
                                   endCenter: origin, endRadius: 0.5, options: [])
            pen.restoreGState()
        }
        switch self {
        case .bloom(let rgb):
            glow([1, 0.67, 0.22, 0.04, 0].map { color(rgb, $0) },
                 locations: [0, 0.21, 0.5, 0.76, 1])
        case .paper, .glass:
            let hot = self == .paper
            glow([color(0xfffbdc, 1), color(hot ? 0xffeb8a : 0xb9ffea, 0.93),
                  color(hot ? 0xff981c : 0x31ecef, 0.77), color(hot ? 0xf4460e : 0x239ede, 0)],
                 locations: [0, 0.52, 0.88, 1])
            if hot {
                pen.addEllipse(in: CGRect(x: 3, y: 3, width: w - 6, height: h - 6))
                pen.clip()
                pen.setStrokeColor(color(0x98250d, 0.22))
                pen.setLineWidth(1.2)
                for y in stride(from: 10, through: 120, by: 9) {
                    pen.move(to: CGPoint(x: 0, y: y))
                    pen.addQuadCurve(to: CGPoint(x: w, y: CGFloat(y)),
                                     control: CGPoint(x: w / 2, y: CGFloat(y - 16)))
                    pen.strokePath()
                }
            }
        case .window(_, _, let slope, let columns, let rows):
            let dy = CGFloat(slope * 2), ph = (h - abs(dy)) / CGFloat(rows)
            let pw = w / CGFloat(columns)
            pen.translateBy(x: 0, y: max(0, -dy))
            pen.concatenate(CGAffineTransform(a: 1, b: dy / w, c: 0, d: 1, tx: 0, ty: 0))
            let colors = [color(0xff882c, 0.51), color(0xffe79a, 0.94), color(0xffb04c, 0.64)]
            if let glass = CGGradient(colorsSpace: space, colors: colors as CFArray,
                                      locations: [0, 0.58, 1]) {
                for x in 0..<columns {
                    for y in 0..<rows {
                        let box = CGRect(x: CGFloat(x) * pw, y: CGFloat(y) * ph, width: pw, height: ph)
                        pen.addRect(box.insetBy(dx: 1.35, dy: 1.4))
                    }
                }
                pen.clip()
                pen.drawLinearGradient(glass, start: .zero, end: CGPoint(x: 0, y: h - abs(dy)), options: [])
            }
        case .insect:
            glow([color(0xfffdd7, 1), color(0xedff86, 1), color(0xccff5d, 0.24), color(0xd0fd52, 0)],
                 locations: [0, 0.105, 0.34, 1])
        case .glints(let rgb):
            for i in 0..<44 {
                let a = CGFloat(i * 47 % 37) / 36
                let b = CGFloat(i) / 44
                let length = 4 + CGFloat(i * 11 % 19)
                let x = w / 2 + (a - 0.5) * (w - length * 2)
                pen.setFillColor(color(rgb, (1 - b) * (0.52 + 0.48 * a)))
                pen.fillEllipse(in: CGRect(x: x - length / 2, y: b * h, width: length, height: 2.5))
            }
        case .stars:
            for (x, y, r) in [(5, 39, 1), (27, 71, 2), (40, 43, 1), (84, 12, 2), (85, 98, 1),
                              (108, 18, 1), (133, 56, 1), (155, 66, 3), (192, 87, 1), (220, 12, 1)] {
                pen.setFillColor(color(0xf7fbff, 0.86))
                pen.fillEllipse(in: CGRect(x: x-r, y: y-r, width: 2*r, height: 2*r))
                if r == 3 {
                    pen.setFillColor(color(0xc5fcff, 0.48))
                    pen.fillEllipse(in: CGRect(x: x-1, y: y-7, width: 2, height: 14))
                    pen.fillEllipse(in: CGRect(x: x-7, y: y-1, width: 14, height: 2))
                }
            }
        }
        return pen.makeImage()
    }
}
