import CoreGraphics

extension SeasonOrnamentInk {
    func display(_ season: VillageSeason) {
        oval(0x39283c, 3, 0, 36, 5, opacity: 0.47)
        oval(0x392536, 0, -1, 32, 3.4, opacity: 0.76)
        let turn: CGFloat = panel == .west ? -1 : 1
        pen.scaleBy(x: turn, y: 1)
        switch season {
        case .spring: blossomJar()
        case .summer: melon()
        case .autumn: harvest()
        case .winter: snow()
        }
    }

    private func jar() {
        // A blue and white jar with a tiny kiln mark on the foot.
        let form = CGMutablePath()
        form.move(to: .init(x: -19, y: -42))
        form.addLine(to: .init(x: 19, y: -42))
        form.addCurve(to: .init(x: 15, y: -3), control1: .init(x: 34, y: -32), control2: .init(x: 29, y: -10))
        form.addQuadCurve(to: .init(x: -15, y: -3), control: .init(x: 0, y: 1))
        form.addCurve(to: .init(x: -19, y: -42), control1: .init(x: -29, y: -10), control2: .init(x: -34, y: -32))
        oval(0x7193be, 0, -3, 16, 3, edge: 1.5)
        paint(form, 0x8995ac, edge: 1.5)
        oval(0xc5dbe4, -2, -24, 23, 20)
        oval(0xfffbe5, -6, -27, 18, 15)
        for x: CGFloat in [-19, -10, 0, 10, 19] {
            let y = -12 - x * x * 0.013
            line(glaze, 1.9, (x - 5, y), (x, y - 2), (x + 4, y))
        }
        for side: CGFloat in [-1, 1] {
            at(side * 14, -23, size: 0.74) { blossom(0, 0, 1, color: glaze) }
        }
        blossom(0, -24, 1.25, color: glaze)
        oval(glaze, 0, -42, 22, 5, edge: 1.4)
        oval(0xffeba4, 0, -43, 20, 3.5)
        oval(0x392d4d, 0, -43, 17, 2.5)
        wash(x: 0, y: -22, radius: 28)
        oval(0xffffff, -19, -31, 2, 3)
        line(glaze, 1.3, (-12, -6), (0, -5), (11, -6))
    }

    private func blossomJar() {
        jar()
        for i in -3...3 {
            let x = CGFloat(i) * 12
            let y = -85 + x * x * 0.021
            line(0x45242e, 2.5, (x * 0.2, -42), (x * 0.66, y + 11), (x, y))
            line(0xa44f2f, 0.9, (x * 0.2 - 0.6, -42), (x * 0.66 - 0.6, y + 11))
            leaf(x * 0.74, y + 14, i < 0 ? -0.95 : 0.84, 0.88)
        }
        let florets: [(CGFloat, CGFloat, CGFloat)] = [
            (-38, -58, 1), (-19, -74, 1.12), (-4, -84, 1), (12, -79, 1.16), (32, -68, 1), (41, -54, 0.82),
            (-30, -70, 0.66), (-19, -54, 1.4), (-9, -65, 1), (2, -54, 1), (14, -66, 0.9), (27, -49, 1.33),
            (14, -48, 0.9), (-30, -43, 0.94), (-1, -72, 0.78), (38, -41, 0.7), (-6, -48, 0.83),
        ]
        let petals: [Int]
        switch panel {
        case .market: petals = [0xffefe3, 0xff8fa4, 0xffc0ce]
        case .west: petals = [0xfff3b4, 0xf96791, 0xffcd77]
        case .east: petals = [0xffebeb, 0x9994ff, 0xffb6c1]
        }
        for (i, p) in florets.enumerated() {
            blossom(p.0, p.1, p.2, color: petals[i % 3])
        }
        leaf(-23, -52, -2.04, 0.89)
        leaf(17, -47, 2.27, 0.72)
        oval(0xffc0d7, 29, -2, 4, 1.7)
    }

    func blossom(_ x: CGFloat, _ y: CGFloat, _ size: CGFloat, color: Int) {
        at(x, y, angle: x * 0.7, size: size) {
            for n in 0..<5 {
                at(0, 0, angle: CGFloat(n) * 2 * .pi / 5) {
                    oval(color, 0, -4.4, 3.6, 5, edge: 0.55)
                    oval(0xfffdea, -1.4, -7.3, 1.45, 1, opacity: 0.77)
                }
            }
            bead(0, 0, 2.75, 0xffb628)
        }
    }

    private func wholeMelon() {
        oval(0x114f43, -10, -35, 32, 31, edge: 1.6)
        oval(0x77ba33, -12, -38, 29, 27)
        for i in -2...2 {
            let x = CGFloat(i) * 11
            let strip = CGMutablePath()
            strip.move(to: .init(x: -10, y: -65))
            strip.addQuadCurve(to: .init(x: -10, y: -10), control: .init(x: -13 + x * 2.7, y: -43))
            strip.addQuadCurve(to: .init(x: -10, y: -65), control: .init(x: -13 + x * 2.7 + 10, y: -36))
            paint(strip, 0x136343)
        }
        wash(x: -10, y: -35, radius: 33)
        line(ink, 4, (-10, -64), (-12, -70), (-5, -74))
        line(0xc7b129, 2, (-11, -64), (-13, -70), (-6, -74))
        leaf(-7, -72, 1.23, 1.03)
        oval(0xe5ffe8, -24, -56, 6, 2, opacity: 0.57)
    }

    private func melon() {
        oval(0x962423, 0, -4, 41, 6, edge: 1.8)
        oval(0xffb434, 0, -6, 41, 5, edge: 1)
        oval(ink, 0, -6, 38, 4)
        switch panel {
        case .market: wholeMelon()
        case .west: at(-14, -6, size: 0.77) { wholeMelon() }
        case .east: at(-19, -7) { soda() }
        }
        let x: CGFloat = panel == .east ? 14 : 11
        at(x, -39, angle: -0.14) {
            for (r, col) in [(CGFloat(34), 0x397642), (31, 0xebf36d), (28, 0xfff8b4), (26, 0xfc3b3a)] {
                let path = CGMutablePath()
                path.addArc(center: .zero, radius: r, startAngle: 0, endAngle: .pi, clockwise: false)
                path.closeSubpath()
                paint(path, col, edge: r == 34 ? 1.6 : 0)
            }
            for x: CGFloat in [-18, -10, -1, 8, 17] {
                at(x, 17 - 0.03 * x * x, angle: -x * 0.044) { oval(0x42213c, 0, 0, 1.5, 2.7) }
            }
            for x: CGFloat in [-13, -5, 4, 12] {
                oval(0xff9874, x, 5, 0.94, 1.68)
                oval(0xffc679, x - 1, 21 - 0.045 * x * x, 1, 0.74)
            }
            line(0xffc6a6, 1.2, (-21, 2), (-4, 1.5), (17, 2))
        }
        leaf(24, -8, 0.72, 0.78)
        blossom(33, -11, 0.82, color: 0xffeacf)
    }

    /// A pale green marble soda bottle for the eastern bathhouse.
    private func soda() {
        shape(
            0x3aabab,
            [
                (-14, -3), (-14, -44), (-8, -52), (-8, -68), (8, -68),
                (8, -52), (14, -44), (14, -3), (10, 0), (-10, 0),
            ], edge: 1.8)
        oval(0xb8eae1, 0, -46, 11, 7)
        bead(1, -47, 4.6, glaze)
        shape(0xffffd9, [(-14, -36), (14, -36), (14, -9), (-14, -9)], edge: 1.1)
        blossom(0, -23, 1.12, color: glaze)
        shape(glaze, [(-11, -72), (11, -72), (11, -64), (-11, -64)], edge: 1.3)
        line(0xedfcf9, 2.4, (-5, -68), (-5, -53), (-10, -44), (-10, -12))
        oval(sun, 7, -41, 1.2, 1.2)
        oval(sun, 3, -39, 0.6, 0.6)
        line(0x166676, 1.6, (5, -61), (5, -51), (11, -43))
        line(0x5adfef, 1.9, (-10, -5), (-1, -4), (9, -5))
        line(sun, 1.6, (-8, -69), (3, -69))
        for (x, y): Point in [(-1, -53), (4, -55), (2, -58), (-1, -62)] {
            oval(0xe5fff5, x, y, 0.96, 0.96)
        }
    }
}
