import CoreGraphics

extension SeasonOrnamentInk {
    func charm(_ season: VillageSeason) {
        line(ink, 3.4, (0, 0), (0, 37))
        line(0xe1a039, 1.5, (-0.6, 0), (-0.6, 37))
        bead(0, 3, 4.3, 0xe8a133)
        bead(0, 14, 3.1)
        switch season {
        case .spring: crane()
        case .summer: windBell()
        case .autumn: mapleCord()
        case .winter: wreath()
        }
    }

    private func strip() {
        // A slip of dyed paper edged with gilt.
        line(ink, 2, (0, 48), (0, 72))
        bead(0, 65, 3, 0xe03428)
        shape(glaze, [(-9, 71), (9, 71), (20, 108), (3, 113)], edge: 1.4)
        line(0xffbc52, 1.5, (-7, 74), (7, 74), (16, 105), (4, 109))
        at(4, 84, size: 0.64) { blossom(0, 0, 1.15, color: 0xfff6d9) }
        line(0x98e5f2, 0.95, (-2, 90), (-1, 93), (5, 94), (8, 98))
        line(sun, 1, (4, 95), (7, 104))
        line(sun, 1, (8, 94), (11, 102))
    }

    private func windBell() {
        strip()
        oval(0x86e4f3, 0, 41, 22, 22, edge: 1.8, opacity: 0.83)
        oval(0x226a9b, 1, 54, 18, 5, edge: 1.2)
        oval(sun, 0, 53, 17, 2.4, opacity: 0.65)
        if panel == .west {
            // The clockmaker's little ringed planet.
            at(0, 39, angle: -0.45) {
                oval(0xf39522, 0, 0, 8.7, 8.7, edge: 1.4)
                oval(0xffe76c, -1, -3, 6, 4)
                line(ink, 5, (-14, -2), (-17, 0), (-10, 3), (5, 4), (17, 1), (13, -2))
                line(0xffc441, 2.7, (-14, -2), (-17, 0), (-10, 3), (5, 4), (17, 1), (13, -2))
            }
        } else {
            // Red goldfish swimming past the reflected window.
            shape(0xd8311d, [(-6, 40), (-18, 33), (-14, 42), (-17, 46)], edge: 1)
            oval(0xf04a29, 3, 39, 11, 6.1, edge: 1.3)
            oval(0xffdb7a, 4, 41, 7, 3)
            oval(ink, 10, 37, 1.45, 1.45)
        }
        wash(x: 0, y: 41, radius: 22)
        line(0xf3ffff, 1.3, (1, 34), (8, 34), (16, 35))
        oval(0xefffff, 11, 31, 1.7, 1.7)
        oval(0xefffff, 7, 29, 1.1, 1.1)
        line(0xffffff, 2.6, (-15, 32), (-11, 27), (-6, 25))
        oval(0xffffff, 14, 44, 1.9, 2.8)
        bead(0, 21, 4, 0xfcb945)
    }

    private func crane() {
        strip()
        at(0, 44, angle: -0.06) {
            shape(0xffda9b, [(-11, 7), (-21, -23), (10, 1), (5, 16)], edge: 1.2)
            shape(0xfffae2, [(-5, 8), (32, -24), (15, 8), (-3, 17)], edge: 1.4)
            shape(panel == .market ? 0xee7761 : glaze, [(-7, 11), (26, -16), (8, 12)], edge: 0.9)
            line(0xffdf87, 1.1, (4, 3), (6, 8), (9, 6), (11, 5), (12, 3))
            shape(0xfff5dd, [(-36, -8), (-25, -12), (-7, 7), (37, -1), (9, 12), (-6, 16), (-25, -7)], edge: 1.5)
            shape(0xda2929, [(-35, -8), (-25, -12), (-25, -7)], edge: 0.8)
            line(0xd88551, 1, (-5, 15), (8, 8), (24, 4))
        }
        blossom(-16, 60, 0.83, color: 0xffadc8)
        blossom(-25, 57, 0.55, color: 0xffddd7)
        bead(0, 26, 4, 0xe7b343)
    }

    private func mapleCord() {
        strip()
        line(ink, 3, (-24, 28), (0, 18), (23, 28))
        line(0xf29726, 1.5, (-24, 28), (0, 18), (23, 28))
        for i in [-1, 1] {
            let x = CGFloat(i) * 24
            line(ink, 2.3, (x, 29), (x, 57))
            bead(x, 30, 3, 0xffda63)
            bead(x, 53, 2.6)
            oval(0xb95721, x, 64, 6.8, 9.2, edge: 1.5)
            oval(0xffc36b, x - 2, 63, 1.8, 4)
            oval(0x744624, x, 58, 7.6, 4, edge: 1)
            line(0xe7a744, 1.5, (x - 4, 57), (x, 56), (x + 3, 56))
        }
        at(0, 52, angle: 0.21, size: 1.06) { maple() }
        bead(0, 19, 4.2, 0xffb644)
    }

    private func wreath() {
        let rim = CGRect(x: -25, y: 22, width: 50, height: 50)
        pen.setLineWidth(11)
        pen.setStrokeColor(DayPalette.color(ink))
        pen.strokeEllipse(in: rim)
        pen.setLineWidth(8.5)
        pen.setStrokeColor(DayPalette.color(0xd18823))
        pen.strokeEllipse(in: rim)
        for i in 0..<27 {
            at(0, 47, angle: CGFloat(i) * 2 * .pi / 27) {
                line(0x994520, 1.5, (-3, -29), (0, -26), (3, -21))
                line(0xffdb66, 2.1, (-2, -29), (1, -26), (3, -23))
            }
        }
        for sign: CGFloat in [-1, 1] {
            at(0, 65) {
                pen.scaleBy(x: sign, y: 1)
                for i in 0..<4 {
                    leaf(6, 1, 0.56 + CGFloat(i) * 0.35, 1.46, green: i % 2 == 0 ? 0x13674e : 0x327830)
                }
                shape(
                    0xfff6d3, [(4, 2), (17, 4), (14, 14), (24, 12), (20, 35), (11, 30), (16, 21), (4, 23)],
                    edge: 1.4)
                line(0xdb342b, 2.3, (12, 27), (20, 24))
                blossom(19, 3, 0.84, color: 0xf23734)
                bead(9, -6, 3.5)
            }
        }
        bead(0, 67, 9.2, 0xf17c18)
        leaf(0, 60, -1.3, 0.58)
        line(ink, 2, (0, 76), (0, 81))
        bead(0, 85, 5, 0xf6b931)
        line(ink, 1.6, (-2, 86), (3, 86))
    }
}
