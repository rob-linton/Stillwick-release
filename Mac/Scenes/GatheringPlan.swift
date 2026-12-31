import CoreGraphics

/// One small sheet per site visit. The ink stays the same size as the
/// rollers move apart. At both ends of the animation only the case shows.
enum GatheringPlan {
    static let width: CGFloat = 76, height: CGFloat = 52
    private static let frames = 13

    static func cell(at offset: Int) -> CGRect {
        let t = min(1, max(0, CGFloat(min(offset - 776, 997 - offset)) / 42))
        let index = (CGFloat(frames - 1) * t * t * (3 - 2 * t)).rounded()
        return CGRect(x: index / CGFloat(frames), y: 0, width: 1 / CGFloat(frames), height: 1)
    }

    static func sheet(_ kind: PlaceKind) -> CGImage? {
        let span = width * CGFloat(frames)
        return StoryInk.drawing(CGSize(width: span, height: height)) { pen in
            for i in 0..<frames {
                let edge = 3 + CGFloat(i) * 2.5
                pen.c.saveGState()
                pen.c.translateBy(x: width * (CGFloat(i) + 0.5) - span / 2, y: 0)
                pen.c.saveGState()
                pen.c.clip(to: CGRect(x: -edge, y: 3, width: 2 * edge, height: 46))
                pen.shape([(-34, 6), (-34, 46), (34, 46), (34, 6)], pen.cream)
                pen.shape([(-31, 9), (-31, 43), (31, 43), (31, 9)], 0x256184)
                for x in stride(from: -24, through: 24, by: 8) {
                    pen.line(CGFloat(x), 10, CGFloat(x), 42, 0.6, 0x598baa)
                }
                for y: CGFloat in [14, 22, 30, 38] { pen.line(-30, y, 30, y, 0.6, 0x598baa) }
                pen.siteSketch(kind)
                pen.c.restoreGState()
                for x in [-edge, edge] {
                    pen.line(x, 4, x, 48, 6.6, pen.ink)
                    pen.line(x, 4, x, 48, 4, pen.gold)
                    pen.line(x, 9, x, 43, 5, 0x993d43)
                    pen.line(x - 0.7, 10, x - 0.7, 42, 1.4, 0xff925c)
                    pen.oval(x, 39, 2.6, 1.3, pen.cream)
                }
                pen.c.restoreGState()
            }
        }
    }
}

private extension StoryInk {
    func siteSketch(_ kind: PlaceKind) {
        line(-23, 15, 23, 15, 1.5, gold)
        switch kind {
        case .bench, .pier:
            for x: CGFloat in [-15, 15] {
                line(x, 17, x, kind == .pier ? 29 : 35, 3, cream)
            }
            line(-19, 25, 19, 25, 3.6, cream)
            if kind == .bench {
                line(-16, 33, 16, 33, 4, cream)
            } else {
                for x: CGFloat in [-16, -6, 4, 14] { line(x, 18, x + 5, 20, 1.3, cream) }
            }
        case .tree, .garden:
            let roots: [CGFloat] = kind == .tree ? [0] : [-13, 0, 13]
            for x in roots {
                line(x, 17, x, 30, 2.4, cream)
                line(x, 21, x + 6, 24, 2.4, gold)
                flower(x, 31, kind == .tree ? 9 : 6, cream)
            }
        case .clock:
            oval(0, 28, 11, 11, cream)
            oval(0, 28, 9, 9, 0x256184)
            line(0, 28, 0, 35, 2, cream)
            line(0, 28, 5, 25, 2, cream)
        case .library, .bakery:
            line(-16, 29, 0, 38, 2.4, cream)
            line(16, 29, 0, 38, 2.4, cream)
            for x: CGFloat in [-12, 12] { line(x, 17, x, 30, 2.4, cream) }
            if kind == .library {
                line(-11, 23, 11, 23, 2, gold)
                for x: CGFloat in [-8, -4, 1, 6] { line(x, 23, x, 28, 2, cream) }
            } else {
                oval(0, 24, 8, 4.5, gold)
                for x: CGFloat in [-5, 0, 5] { line(x - 1, 27, x + 1, 24, 1.4, cream) }
            }
        case .festival:
            for x: CGFloat in [-16, 16] { line(x, 17, x, 36, 2.2, cream) }
            line(-20, 34, 20, 34, 2.6, cream)
            for x: CGFloat in [-9, 0, 9] {
                line(x, 34, x, 27, 1.5, gold)
                oval(x, 26, 3, 4.5, gold)
            }
        }
    }
}
