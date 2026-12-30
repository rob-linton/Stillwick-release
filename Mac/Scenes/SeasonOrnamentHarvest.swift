import CoreGraphics

extension SeasonOrnamentInk {
    func harvest() {
        // Bowed heads of grain peep out behind the squash.
        for i in 0...3 {
            let f = CGFloat(i)
            at(10, -8, angle: 0.03 + f * 0.14, size: 1 - f * 0.06) {
                line(ink, 2.8, (0, 0), (0, -64), (3, -85))
                line(0xf6b83d, 1.5, (0, 0), (0, -64), (3, -85))
                for j in 0..<8 {
                    let side: CGFloat = j % 2 == 0 ? 1 : -1
                    at(side * 3 + CGFloat(j) * 0.19, -48 - CGFloat(j) * 4, angle: side * 0.59) {
                        line(0xffd662, 1, (0, 0), (0, -11))
                        oval(0xe89226, 0, 0, 2.7, 5.4, edge: 0.9)
                        oval(0xffed90, -0.4, -2, 1.6, 2.6)
                    }
                }
            }
        }
        leaf(14, -21, 0.9, 1.58, green: 0xb95720)
        at(-11, -3) { pumpkin(0xfc7818, 0xffbd27) }
        switch panel {
        case .market: at(22, 1, size: 0.64) { pumpkin(0xe74c15, 0xff9710) }
        case .west: at(22, 1, size: 0.64) { pumpkin(0x247363, 0x9aba3f) }
        case .east: at(25, -1) { persimmons() }
        }
        at(-30, -8, angle: -0.76, size: 0.77) { maple() }
    }

    private func persimmons() {
        for (x, y): Point in [(2, -29), (-11, -10), (10, -10)] {
            oval(0xdf441a, x, y, 12, 10, edge: 1.35)
            oval(0xfa8f16, x - 1, y - 1, 10, 7)
            leaf(x, y - 8, 1.83, 0.44)
            leaf(x, y - 8, -1.69, 0.43)
            oval(sun, x - 5, y - 2, 2.5, 1.8)
        }
    }

    private func pumpkin(_ shade: Int, _ light: Int) {
        line(ink, 7, (0, -39), (-2, -54), (-8, -55))
        line(0x626029, 4.6, (0, -39), (-2, -54), (-8, -55))
        line(0xd0c041, 1.2, (-2, -41), (-4, -52), (-8, -54))
        leaf(-4, -51, -1.97, 0.93)
        for i in [-2, 2, -1, 1, 0] {
            let x = CGFloat(i) * 10.4
            at(x, -23 - abs(x) * 0.084, angle: x * 0.014) {
                let h = 23 - abs(x) * 0.16
                oval(shade, 0, 0, 12.7, h, edge: 1.56)
                oval(light, -1.5, -3, 10, h - 4.5)
                oval(shade, 1, 1, 9.3, h - 5)
                oval(0xffe578, -3, -h + 5, 4.4, 2)
                line(light, 1.4, (-8, -8), (-9, -2), (-8, 5))
                oval(light, -3, -11, 1, 2.35)
                oval(light, 0, -10, 0.8, 1)
            }
        }
        wash(x: 0, y: -23, radius: 34)
    }

    func maple() {
        line(ink, 2, (4, 10), (0, 0))
        line(0xf6a225, 1, (4, 10), (0, 0))
        shape(
            0xd7421a,
            [
                (0, 1), (-14, 3), (-10, -2), (-21, -10), (-8, -8), (-12, -18),
                (-4, -12), (0, -27), (4, -12), (12, -18), (9, -9), (22, -12), (10, -1), (16, 3),
            ], edge: 1.1)
        line(0xffce42, 1.6, (0, 1), (0, -20))
        line(0xffa024, 1.4, (-16, -8), (0, 0), (15, -9))
        line(0xffa024, 1, (-9, -13), (0, 0), (9, -13))
    }

    func snow() {
        oval(0x8ca9c1, 0, -4, 43, 8, edge: 1.25)
        oval(0xfafdff, -1, -7, 42, 6)
        at(-12, -5) { rabbit() }
        if panel == .east {
            // Kagami mochi at the bathhouse, capped with a single orange.
            at(24, -4) {
                oval(0x9c1723, 0, 0, 20, 4, edge: 1.4)
                line(0xffc758, 1.2, (-16, 0), (-7, 1), (14, 0))
                for (y, r): Point in [(-7, 16), (-16, 12)] {
                    oval(0xd0bdba, 0, y, r, 7, edge: 1)
                    oval(0xfff1cf, 0, y - 1.6, r - 0.8, 5.8)
                }
                bead(0, -26, 6, 0xfe8d14)
                leaf(0, -31, 1.02, 0.61)
            }
        } else {
            at(22, 0, size: 0.64) {
                pen.scaleBy(x: -1, y: 1)
                rabbit()
            }
        }
        leaf(-20, -4, -1.49, 0.72)
        leaf(-17, -3, -0.6, 0.68)
        bead(-19, -6, 4.1)
        bead(-25, -8, 3.9)
        bead(-23, -4, 3.25)
    }

    private func rabbit() {
        // Yuki usagi with leaf ears, berry eyes and a tiny wool scarf.
        leaf(0, -32, -0.82, 1.72, green: 0x225b4a)
        leaf(7, -34, -0.28, 1.6, green: 0x318058)
        oval(0xcadeef, -24, -14, 8, 8, edge: 1.2)
        oval(0xfffef1, -25, -16, 6, 5)
        oval(0xa2c7e5, 0, -21, 26, 22, edge: 1.4)
        oval(0xfffdf1, -1, -24, 24.5, 19)
        oval(0xfbd2c1, 1, -21, 5.8, 2.5)
        bead(8, -25, 3.25, 0xb51a1c)
        bead(23, -24, 2.7, 0xb51a1c)
        line(0x902e1e, 1.3, (15, -21), (17, -20), (18, -21))
        wash(x: 0, y: -21, radius: 28)
        let scarf = panel == .west ? 0x2459a4 : 0xd2272e
        shape(scarf, [(-17, -14), (-26, -12), (-39, -19), (-35, -9), (-23, -6), (-16, -8)], edge: 1.2)
        shape(
            scarf, [(-25, -19), (-12, -15), (10, -14), (25, -17), (23, -11), (11, -8), (-9, -9), (-24, -12)],
            edge: 1.3)
        line(0xffcc67, 1.4, (-22, -17), (-11, -14), (10, -13), (22, -15))
        line(sun, 2, (-19, -11), (-19, -16))
        bead(-18, -13, 3.9, 0xf9a625)
    }
}
