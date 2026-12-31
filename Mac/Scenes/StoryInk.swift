import CoreGraphics
import Foundation

/// Small transparent stamps. Origin is at pavement level directly beneath
/// the table, so seasonal decorations and gifts can be edited independently.
struct StoryInk {
    static let size = CGSize(width: 488, height: 294)
    let c: CGContext
    let ink = 0x3a2334, gold = 0xf7b142, cream = 0xfff8c9, jade = 0x168079

    static func drawing(_ size: CGSize, density: CGFloat = 2, paint: (Self) -> Void) -> CGImage? {
        guard let c = CGContext(data: nil, width: Int(size.width*density), height: Int(size.height*density),
              bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        c.scaleBy(x: density, y: density)
        c.translateBy(x: size.width/2, y: 0)
        c.setLineCap(.round)
        c.setLineJoin(.round)
        paint(Self(c: c))
        return c.makeImage()
    }

    func oval(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ color: Int) {
        c.setFillColor(DayPalette.color(color))
        c.fillEllipse(in: CGRect(x: x-w, y: y-h, width: 2*w, height: 2*h))
    }

    func line(_ x: CGFloat, _ y: CGFloat, _ a: CGFloat, _ b: CGFloat, _ w: CGFloat, _ color: Int) {
        c.setStrokeColor(DayPalette.color(color))
        c.setLineWidth(w)
        c.move(to: CGPoint(x: x, y: y))
        c.addLine(to: CGPoint(x: a, y: b))
        c.strokePath()
    }

    func shape(_ points: [(CGFloat,CGFloat)], _ color: Int) {
        c.beginPath()
        for (x,y) in points {
            if c.isPathEmpty { c.move(to: CGPoint(x: x, y: y)) }
            else { c.addLine(to: CGPoint(x: x, y: y)) }
        }
        c.closePath()
        c.setLineWidth(1.2)
        c.setStrokeColor(DayPalette.color(ink))
        c.setFillColor(DayPalette.color(color))
        c.drawPath(using: .fillStroke)
    }

    func flower(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ tone: Int) {
        oval(x,y,r,r,0xa84352)
        for j in 0..<5 {
            let a = 2 * CGFloat.pi * CGFloat(j) / 5
            let u = x+0.63*r*cos(a), v = y+0.63*r*sin(a)
            oval(u,v,0.52*r,0.52*r,tone)
            oval(u,v+0.22*r,0.34*r,0.15*r,cream)
        }
        oval(x,y,0.39*r,0.39*r,0xd25538)
        oval(x,y+0.11*r,0.23*r,0.23*r,gold)
    }

    static func parcel(_ kind: StoryKind, delivery: Bool = false) -> CGImage? {
        drawing(CGSize(width: 48, height: 48), density: 3) { pen in
            let ink = pen.ink, gold = pen.gold, cream = pen.cream
            if kind == .flowers {
                for (x,y,tone) in [(-10,33,0xff8190), (0,39,0xffc8bf), (10,32,0xe54659), (1,27,0xffac52)] {
                    let u = CGFloat(x), v = CGFloat(y)
                    pen.line(0,5,u,v,2.8,0x234848)
                    pen.line(0,16,u * 1.4,v-7,5.1,0x5e963c)
                    pen.flower(u,v,7.5,tone)
                }
                pen.line(-4,17,4,17,4.3,ink)
                pen.line(-4,17,4,17,2.8,gold)
                pen.line(-1,16,-6,6,2.3,0xd43d3a)
            } else if kind == .traveller {
                for side: CGFloat in [-1,1] {
                    pen.line(6*side,32,6*side,40,4,ink)
                    pen.line(0,40,6*side,40,4,ink)
                }
                pen.shape([(-21,9),(-20,33),(20,33),(21,9)],0xb75d32)
                pen.line(-18,30,18,30,2,0xffad4d)
                pen.line(-19,26,19,26,1.7,ink)
                for x: CGFloat in [-13,13] {
                    pen.line(x,10,x,32,4,0x66352c)
                    pen.oval(x,24,2.7,2.7,gold)
                }
                pen.shape([(-8,25),(-5,13),(5,15),(2,27)],cream)
                pen.flower(-2,20,3.7,0xe14a45)
            } else {
                let base = kind == .share ? 0xaf2949 : 0x125566
                let silk = kind == .share ? 0xf25757 : 0x48bfad
                pen.shape([(-19,9),(-18,25),(-5,35),(4,35),(18,25),(19,9),(12,6),(-12,6)],base)
                pen.shape([(-18,25),(-4,35),(16,26),(-12,11)],silk)
                pen.line(-15,25,-4,32,1.5,cream)
                pen.line(-12,10,13,25,2,gold)
                pen.flower(7,15,6,cream)
                pen.line(-5,35,4,35,5,ink)
                pen.line(-5,35,4,35,3,gold)
                pen.shape([(0,35),(-11,41),(-10,45),(0,40),(8,45),(10,41)],silk)
                if delivery { pen.deliverySash() }
            }
        }
    }
}
