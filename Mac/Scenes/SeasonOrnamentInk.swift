import CoreGraphics

/// Small gouache shapes with a warm ink edge, in downward painting coordinates.
struct SeasonOrnamentInk {
    typealias Point = (CGFloat, CGFloat)
    let pen: CGContext
    let panel: StreetPanel
    let ink = 0x502f34
    let sun = 0xfff5c2
    var glaze: Int {
        switch panel {
        case .market: return 0x195583
        case .west: return 0x047d74
        case .east: return 0x42519c
        }
    }

    init?(box: CGRect, panel: StreetPanel) {
        guard
            let pen = CGContext(
                data: nil, width: Int(box.width * 2), height: Int(box.height * 2),
                bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { return nil }
        self.pen = pen
        self.panel = panel
        pen.translateBy(x: -2 * box.minX, y: 2 * box.maxY)
        pen.scaleBy(x: 2, y: -2)
        pen.setLineCap(.round)
        pen.setLineJoin(.round)
    }

    func at(_ x: CGFloat, _ y: CGFloat, angle: CGFloat = 0, size: CGFloat = 1, _ draw: () -> Void) {
        pen.saveGState()
        pen.translateBy(x: x, y: y)
        pen.rotate(by: angle)
        pen.scaleBy(x: size, y: size)
        draw()
        pen.restoreGState()
    }

    func line(_ color: Int, _ width: CGFloat, _ points: Point...) {
        pen.beginPath()
        for (i, p) in points.enumerated() {
            let xy = CGPoint(x: p.0, y: p.1)
            if i == 0 { pen.move(to: xy) } else { pen.addLine(to: xy) }
        }
        pen.setStrokeColor(DayPalette.color(color))
        pen.setLineWidth(width)
        pen.strokePath()
    }

    func shape(_ color: Int, _ points: [Point], edge: CGFloat = 0) {
        let path = CGMutablePath()
        for (i, p) in points.enumerated() {
            let xy = CGPoint(x: p.0, y: p.1)
            if i == 0 { path.move(to: xy) } else { path.addLine(to: xy) }
        }
        path.closeSubpath()
        paint(path, color, edge: edge)
    }

    func oval(
        _ color: Int, _ x: CGFloat, _ y: CGFloat, _ rx: CGFloat, _ ry: CGFloat,
        edge: CGFloat = 0, opacity: CGFloat = 1
    ) {
        let ellipse = CGPath(ellipseIn: CGRect(x: x - rx, y: y - ry, width: rx * 2, height: ry * 2), transform: nil)
        paint(ellipse, color, edge: edge, opacity: opacity)
    }

    func paint(_ path: CGPath, _ color: Int, edge: CGFloat = 0, opacity: CGFloat = 1) {
        pen.setFillColor(DayPalette.color(color, opacity))
        pen.setStrokeColor(DayPalette.color(ink))
        pen.setLineWidth(edge)
        pen.addPath(path)
        pen.drawPath(using: edge > 0 ? .fillStroke : .fill)
    }

    /// Glaze the cel colours on a rounded form with sunlight from the shop front.
    /// Source-atop preserves the edges of the ink, including the gaps in the cord.
    func wash(x: CGFloat, y: CGFloat, radius: CGFloat) {
        let colors = [
            DayPalette.color(0xffef95, 0.29), DayPalette.color(0xffeba3, 0),
            DayPalette.color(0x73374d, 0.16), DayPalette.color(0x29163f, 0.44),
        ]
        guard
            let ramp = CGGradient(
                colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
                colors: colors as CFArray, locations: [0, 0.52, 0.8, 1])
        else { return }
        pen.saveGState()
        pen.setBlendMode(.sourceAtop)
        pen.addEllipse(in: CGRect(x: x - radius, y: y - radius, width: 2 * radius, height: 2 * radius))
        pen.clip()
        pen.drawRadialGradient(
            ramp, startCenter: CGPoint(x: x - radius * 0.45, y: y - radius * 0.56),
            startRadius: 0, endCenter: CGPoint(x: x, y: y), endRadius: radius, options: [])
        pen.restoreGState()
    }

    func leaf(_ x: CGFloat, _ y: CGFloat, _ angle: CGFloat, _ size: CGFloat, green: Int = 0x488337) {
        at(x, y, angle: angle, size: size) {
            let path = CGMutablePath()
            path.move(to: .zero)
            path.addQuadCurve(to: .init(x: 0, y: -22), control: .init(x: -10, y: -8))
            path.addQuadCurve(to: .zero, control: .init(x: 9, y: -6))
            paint(path, green, edge: 1.2)
            line(0xc8dc54, 1.25, (0, -2), (-1, -12), (0, -18))
        }
    }

    func bead(_ x: CGFloat, _ y: CGFloat, _ size: CGFloat, _ color: Int = 0xe53725) {
        oval(color, x, y, size, size, edge: 0.95)
        oval(sun, x - size * 0.32, y - size * 0.36, 0.32 * size, 0.28 * size)
    }
}
