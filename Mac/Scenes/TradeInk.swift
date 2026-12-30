import CoreGraphics

/// Counter goods are small reusable stamps. The painted tops stay in
/// place while the count changes. All dimensions here are in ink points.
enum TradeInk: Hashable {
    case letter, flour, roll, peach, trout
    case basket(Int, fish: Int, bakery: Bool)

    init?(_ call: MarketCall) {
        switch call {
        case .letter: self = .letter
        case .flour: self = .flour
        case .fruit, .fruitCart: self = .peach
        case .fish, .landing: self = .trout
        case .bread, .giftLoaf, .provision: self = .roll
        default: return nil
        }
    }

    func image() -> CGImage? {
        guard let context = CGContext(data: nil, width: 192, height: 128,
            bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        context.scaleBy(x: 2, y: 2)
        context.setLineJoin(.round)
        context.setLineCap(.round)
        let ink = 0x533139
        func shape(_ fill: Int, _ points: [(CGFloat, CGFloat)], line: CGFloat = 1.4) {
            context.beginPath()
            for (x, y) in points {
                if context.isPathEmpty { context.move(to: CGPoint(x: x, y: y)) }
                else { context.addLine(to: CGPoint(x: x, y: y)) }
            }
            context.closePath()
            context.setLineWidth(line)
            context.setStrokeColor(DayPalette.color(ink))
            context.setFillColor(DayPalette.color(fill))
            context.drawPath(using: .fillStroke)
        }
        func oval(_ fill: Int, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) {
            context.setFillColor(DayPalette.color(fill))
            context.fillEllipse(in: CGRect(x: x, y: y, width: w, height: h))
        }
        func good(_ kind: TradeInk, _ x: CGFloat, _ y: CGFloat, _ scale: CGFloat) {
            context.saveGState()
            defer { context.restoreGState() }
            context.translateBy(x: x, y: y)
            context.scaleBy(x: scale, y: scale)
            switch kind {
            case .letter:
                shape(0xffdda8, [(-36,-22),(36,-22),(36,22),(-36,22)], line: 3)
                shape(0xfff6d7, [(-36,22),(0,-5),(36,22)], line: 2)
                oval(0xc63730,-7,-9,14,14)
                oval(0xffb94b,-4,-2,5,5)
            case .flour:
                shape(0xaa6334, [(-24,-25),(-26,-8),(-12,16),(-18,27),(15,29),(9,16),(26,-9),(22,-25)], line: 3)
                oval(0xf1c78b,-24,-21,43,37)
                oval(0xffefd0,-19,-5,24,18)
                shape(0xc94331, [(-15,13),(12,14),(14,20),(-14,19)])
                oval(0xb66434,-3,-17,8,21)
            case .roll:
                oval(ink,-38,-20,76,40)
                oval(0xb96329,-35,-16,70,35)
                oval(0xf9b642,-33,-9,65,28)
                for i: CGFloat in [-20,-3,14] { oval(0xffecaa,i,2,8,14) }
            case .peach:
                oval(ink,-26,-27,52,48)
                oval(0xf5884c,-24,-24,47,44)
                oval(0xc23541,-5,-21,26,39)
                oval(0xffed9a,-18,1,12,15)
                shape(0x658534, [(0,16),(11,28),(32,28),(22,18)])
            case .trout:
                shape(0x479cac, [(-26,3),(-42,17),(-41,-17),(-23,-4)], line: 3)
                oval(ink,-29,-19,69,38)
                oval(0x3e8c99,-27,-17,65,33)
                oval(0xc5f7de,-23,-15,60,17)
                oval(ink,19,0,8,8)
                oval(0xffffff,21,4,3,3)
            case .basket: break
            }
        }
        if case let .basket(count, fish, bakery) = self {
            shape(0x743d26, [(4,29),(91,29),(84,4),(13,4)])
            for i in 0..<count {
                let x = 18 + CGFloat(i % 4)*20, y = 29 + CGFloat(i / 4)*9
                good(bakery ? .roll : .peach, x, y, bakery ? 0.27 : 0.39)
            }
            for i in 0..<fish { good(.trout, 21 + CGFloat(i % 3)*26, 23 + CGFloat(i / 3)*8, 0.32) }
            shape(0xcc7737, [(3,24),(92,24),(85,3),(11,3)])
            shape(0xffca64, [(2,26),(94,26),(94,20),(2,20)])
            shape(0xf9a448, [(7,13),(90,13),(89,9),(8,9)])
        } else { good(self, 48, 32, 1) }
        return context.makeImage()
    }
}
