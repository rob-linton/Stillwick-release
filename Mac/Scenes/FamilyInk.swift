import CoreGraphics

enum FamilyInk {
    case arch, wreath, flower, key, notebook, medallion, loaf, tool(LifeTrade)

    static func setting(_ occasion: FamilyOccasion) -> Self? {
        switch occasion {
        case .funeral: return .wreath
        case .wedding: return .arch
        default: return nil
        }
    }

    static func gift(_ scene: FamilyAppearance) -> Self? {
        switch scene.occasion {
        case .wedding: return .medallion
        case .courtship, .help, .retirement: return .flower
        case .lesson: return scene.people.dropFirst().first?.trade == .baker ? .loaf : .notebook
        case .inheritance, .succession: return .key
        case .work: return scene.people.first?.trade.map { .tool($0) }
        default: return nil
        }
    }

    func bounds(height: CGFloat) -> CGRect {
        let scale = height / 200
        let size: CGSize
        switch self {
        case .arch: size = CGSize(width: 278, height: 266)
        case .wreath: size = CGSize(width: 103, height: 171)
        default: size = CGSize(width: 41, height: 41)
        }
        return CGRect(x: 0, y: 0, width: size.width*scale, height: size.height*scale)
    }

    func image() -> CGImage? {
        let rect = bounds(height: 200)
        guard let c = CGContext(data: nil, width: Int(rect.width*2), height: Int(rect.height*2),
            bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        c.scaleBy(x: 2, y: 2)
        c.setLineJoin(.round)
        c.setLineCap(.round)
        c.translateBy(x: rect.midX, y: 0)
        draw(c)
        return c.makeImage()
    }

    private func draw(_ c: CGContext) {
        let ink = 0x533043, cream = 0xfff7d3, gold = 0xffcd58, brass = 0xca712b
        func dot(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ fill: Int) {
            c.setFillColor(DayPalette.color(fill))
            c.fillEllipse(in: CGRect(x: x-r, y: y-r, width: 2*r, height: 2*r))
        }
        func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ rgb: Int) {
            c.setFillColor(DayPalette.color(rgb))
            c.fill(CGRect(x: x, y: y, width: w, height: h))
        }
        func line(_ x: CGFloat, _ y: CGFloat, _ a: CGFloat, _ b: CGFloat, _ w: CGFloat, _ rgb: Int) {
            c.setLineWidth(w)
            c.setStrokeColor(DayPalette.color(rgb))
            c.move(to: CGPoint(x: x, y: y))
            c.addLine(to: CGPoint(x: a, y: b))
            c.strokePath()
        }
        func ring(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ w: CGFloat, _ rgb: Int) {
            c.setLineWidth(w)
            c.setStrokeColor(DayPalette.color(rgb))
            c.strokeEllipse(in: CGRect(x: x-r, y: y-r, width: r*2, height: r*2))
        }
        func bloom(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ pink: Bool) {
            dot(x, y, r*1.12, pink ? 0xa1344d : 0x8b7996)
            for i in 0..<5 {
                let t = CGFloat(i)*2*CGFloat.pi/5
                dot(x+r*0.6*cos(t), y+r*0.6*sin(t), r*0.46, pink ? 0xffb3b0 : cream)
            }
            dot(x, y, r*0.45, pink ? 0xe95854 : brass)
            dot(x, y+0.4, r*0.3, gold)
        }
        func foliage(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ n: Int) {
            let d: CGFloat = n.isMultiple(of: 2) ? 1 : -1
            dot(x, y, r*1.35, 0x254756)
            line(x, y, x+r*1.3*d, y+r, r*1.18, 0x46805c)
            line(x, y, x-r*d, y-r*0.48, r*0.85, 0x7dae56)
            line(x+2*d, y, x+r*1.4*d, y+r, 1.1, 0xc9e675)
        }
        switch self {
        case .loaf:
            if let bread = TradeInk.roll.image() {
                c.draw(bread, in: CGRect(x: -20, y: 8, width: 40, height: 26))
            }
        case .arch:
            for sign: CGFloat in [-1, 1] {
                let x = sign*114
                box(x-6, 6, 12, 164, ink)
                box(x-4, 6, 8, 164, brass)
                box(x-2, 6, 3, 164, gold)
                for y: CGFloat in [6,32,115,154] {
                    line(x-9,y,x+9,y,9,ink)
                    line(x-9,y,x+9,y,6,gold)
                    line(x-8,y+1,x+7,y+1,2,cream)
                }
                for n in 0..<14 {
                    let y = 150-CGFloat(n)*9
                    let px = x+sin(CGFloat(n)*0.72)*6
                    foliage(px,y,6,n)
                    if n.isMultiple(of: 3) { bloom(px,y,5,n.isMultiple(of: 2)) }
                }
            }
            for (w, rgb) in [(20,ink),(15,brass),(11,gold),(7,cream)] {
                c.setStrokeColor(DayPalette.color(rgb))
                c.setLineWidth(CGFloat(w))
                c.move(to: CGPoint(x: -114, y: 151))
                c.addCurve(to: CGPoint(x: 114, y: 151), control1: CGPoint(x: -111, y: 272),
                           control2: CGPoint(x: 111, y: 272))
                c.strokePath()
            }
            for n in 0...42 {
                let t = CGFloat(n)*CGFloat.pi/42
                let x = 114*cos(t), y = 149+94*sin(t)
                foliage(x,y,8+2*sin(CGFloat(n)),n)
                if n.isMultiple(of: 7) {
                    line(x,y-8,x,y-24,1.7,gold)
                    dot(x,y-26,4,brass)
                    dot(x,y-25,3,cream)
                }
            }
            for n in 0...24 {
                let t = CGFloat(n)*CGFloat.pi/24
                let x = 114*cos(t), y = 149+94*sin(t)
                let drift = 3*sin(2.1*CGFloat(n))
                bloom(x+drift,y+drift,5+CGFloat(n%4), n%3 != 0)
                if n.isMultiple(of: 3) { bloom(x+4,y-7,4,true) }
            }
            ring(-8,236,12,6,ink)
            ring(8,236,12,6,ink)
            ring(-8,236,12,4,gold)
            ring(8,236,12,4,gold)
        case .wreath:
            for side: CGFloat in [-1,1] {
                line(side*28,4,0,122,8,ink)
                line(side*28,4,0,122,4,0xa16745)
            }
            ring(0,120,36,17,0x374356)
            for n in 0..<26 {
                let t = CGFloat(n)*CGFloat.pi/13
                foliage(36*cos(t),120+36*sin(t),7,n)
            }
            for n in 0..<14 {
                let t = CGFloat(n)*CGFloat.pi/7
                bloom(36*cos(t),120+36*sin(t),n.isMultiple(of: 2) ? 6 : 4.7,false)
            }
            line(-4,85,-21,60,9,0x2a2945)
            line(1,85,21,54,9,0x34325b)
            dot(0,85,6,gold)
            for side: CGFloat in [-1,1] {
                let x = side*15
                box(x-7,7,14,28,ink)
                box(x-5,8,10,25,cream)
                line(x,35,x-1,41,6,brass)
                line(x,35,x-1,40,3,gold)
            }
            line(-28,4,28,4,6,ink)
            line(-27,5,27,5,2,brass)
        case .flower, .tool(.florist):
            line(-4,7,3,31,3,0x396748)
            line(0,19,-8,23,5,0x77a734)
            line(1,22,8,25,4,0x578252)
            bloom(2,30,8,true)
        case .key:
            line(-9,9,8,27,6,ink)
            line(-9,9,8,27,4,gold)
            line(-10,9,-6,5,3,gold)
            line(-6,13,-2,9,3,gold)
            ring(8,28,7,7,ink)
            ring(8,28,7,4,gold)
        case .medallion:
            ring(0,20,8,5,ink)
            ring(0,20,8,3,gold)
            dot(0,28,4,cream)
        case .tool(.clockmaker):
            dot(0,19,14,ink)
            dot(0,19,12,gold)
            dot(0,19,9,cream)
            line(0,19,-4,24,2,ink)
            line(0,19,6,20,2,ink)
            dot(0,19,2,brass)
        case .tool(.carpenter):
            line(-6,6,4,25,6,ink)
            line(-6,6,4,25,3,brass)
            line(-5,32,12,25,11,ink)
            line(-5,32,12,25,7,0x6b7d83)
            line(-6,35,11,28,2,cream)
        case .tool(.doctor):
            box(-5,23,10,11,ink)
            box(-3,26,6,7,brass)
            dot(0,17,11,ink)
            dot(0,17,9,0x52bdbe)
            dot(-3,21,3,cream)
            box(-8,11,16,5,cream)
        case .tool(.musician):
            line(-10,10,9,32,7,ink)
            line(-10,10,9,32,4,brass)
            for i in -2...2 { dot(CGFloat(3*i),21+CGFloat(i)*3.4,1.6,gold) }
        case .notebook, .tool:
            box(-13,9,26,24,ink)
            box(-11,11,22,20,0x34817e)
            box(-11,28,22,3,cream)
            box(-7,13,2,15,gold)
            box(-1,19,8,4,cream)
        }
    }
}
