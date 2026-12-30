import CoreGraphics
import Foundation

/// Paint once per flight at the scale of the native street films. Short,
/// curved bands and translucent sails follow the volume of the envelope.
extension StoryInk {
    static func passengerSilk() -> CGImage? {
        drawing(CGSize(width: 220, height: 126)) { pen in
            pen.balloonTail()
            pen.envelope()
            pen.emblem()
        }
    }

    private func balloonTail() {
        for flip: CGFloat in [-1, 1] {
            c.saveGState()
            c.translateBy(x: -71, y: 62)
            c.scaleBy(x: 1, y: flip)
            shape([(0,-3),(-17,10),(-35,33),(-9,31),(16,13)],0xae2c38)
            line(-31,31,-12,15,2,gold)
            line(-26,28,4,18,1.5,cream)
            line(-17,20,-8,13,1,0xf69242)
            line(-24,31,-3,29,1.8,0xfe6749)
            c.restoreGState()
        }
    }

    private func envelope() {
        let body = CGRect(x: -87, y: 10, width: 178, height: 104)
        c.saveGState()
        c.addEllipse(in: body)
        c.clip()
        let tones = [0x154255,0x16737a,0x35bdb2,0xbcf4cc].map { DayPalette.color($0) }
        let wash = CGGradient(colorsSpace: nil, colors: tones as CFArray, locations: [0,0.38,0.7,1])!
        c.drawLinearGradient(wash, start: CGPoint(x: 0, y: 10), end: CGPoint(x: 0,y: 114), options: [])
        // The meridians meet at the two poles. Alternating bands of cream
        // and teal taper around the hull instead of ending in straight lines.
        func seam(_ n: CGFloat, _ w: CGFloat, _ color: Int) {
            c.beginPath()
            c.move(to: CGPoint(x: -87, y: 62))
            c.addCurve(to: CGPoint(x: 91, y: 62), control1: CGPoint(x: -60, y: 62+n),
                       control2: CGPoint(x: 59, y: 62+n))
            c.setLineWidth(w)
            c.setStrokeColor(DayPalette.color(color))
            c.strokePath()
        }
        for item: (CGFloat,CGFloat,Int) in [(54,34,0xffebae),(-21,-40,0xe4b574)] {
            let (u,v,color) = item
            c.beginPath()
            c.move(to: CGPoint(x: -87, y: 62))
            c.addCurve(to: CGPoint(x: 91,y: 62), control1: CGPoint(x: -60, y: 62+u),
                       control2: CGPoint(x: 59, y: 62+u))
            c.addCurve(to: CGPoint(x: -87,y: 62), control1: CGPoint(x: 59,y:62+v),
                       control2: CGPoint(x: -60,y:62+v))
            c.closePath()
            c.setFillColor(DayPalette.color(color))
            c.fillPath()
            seam(u,1.5,0x7e4c35)
            seam(v,1.5,0x914b2d)
            seam(u-1.6,1.8,cream)
            seam(v+2,1.6,gold)
        }
        seam(10,1.2,0x287377)
        seam(12,0.7,0xb3f9d1)
        seam(-55,2.5,0x56343b)
        seam(-54,1.1,gold)
        for i in -3...3 {
            let x = CGFloat(i)*23
            c.move(to: CGPoint(x: x*0.73+2, y: 3))
            c.addCurve(to: CGPoint(x: x*0.73+2,y:121), control1: CGPoint(x: x*1.23+2,y:31),
                       control2: CGPoint(x: x*1.23+2,y:92))
            c.setLineWidth(2.5)
            c.setStrokeColor(DayPalette.color(0x673936))
            c.replacePathWithStrokedPath()
            let belt = c.path!
            c.setFillColor(DayPalette.color(0x683737))
            c.fillPath()
            c.addPath(belt)
            c.setLineWidth(0.75)
            c.setStrokeColor(DayPalette.color(gold))
            c.strokePath()
        }
        // Light catches the silk in broad, soft washes behind the crest.
        let sun = [DayPalette.color(0xfff6ce,0.52), DayPalette.color(0xfffac5,0)]
        if let highlight = CGGradient(colorsSpace: nil, colors: sun as CFArray, locations: [0,1]) {
            let center = CGPoint(x: -28, y: 100)
            c.drawRadialGradient(highlight,startCenter: center,startRadius: 0,
                                 endCenter: center,endRadius: 49,options: [])
        }
        for i in -3...3 {
            let x = CGFloat(i)*24 + 2
            let y = 69 - abs(CGFloat(i))*1.8
            oval(x,y,2.8,2.8,0x74372a)
            oval(x,y,2.1,2.1,gold)
            oval(x-0.3,y+0.7,1.2,1.1,cream)
        }
        c.restoreGState()
        c.setStrokeColor(DayPalette.color(ink))
        c.setLineWidth(2.8)
        c.strokeEllipse(in: body)
        c.setStrokeColor(DayPalette.color(0xffcf5c))
        c.setLineWidth(1.2)
        c.strokeEllipse(in: body.insetBy(dx: 2,dy: 2))
        for i: CGFloat in [-1, 1] {
            let x = i * 86 + 2
            oval(x,62,6,16,ink)
            oval(x,62,4.5,14,gold)
            oval(x-1,65,1.7,9,cream)
            oval(x+7*i,62,5,6,ink)
            oval(x+7*i,63,3.4,4.2,gold)
            oval(x+6*i,64,1.7,1.8,cream)
        }
    }

    private func emblem() {
        for item: (CGFloat,Int) in [(22,ink),(20,gold),(19,0x963731),(17,0xbc3442)] {
            oval(2,63,item.0,item.0,item.1)
        }
        for i in 0..<20 {
            let a = CGFloat(i) * .pi / 10
            oval(2 + 18*cos(a),63 + 18*sin(a),0.66,0.66,cream)
        }
        for j in -3...3 {
            let a = CGFloat(j) * 0.35
            let x = 2 + 13*sin(a), y = 60 + 14*cos(a)
            line(2,56,x,y,5,gold)
            line(2,57,x,y,1,cream)
        }
        line(2,56,5,51,2.5,gold)
        oval(2,115,6,4,ink)
        oval(2,116,4,2.7,gold)
        for side: CGFloat in [-1,1] {
            oval(side * 41 + 2,67,4,4,ink)
            oval(side * 41 + 2,67,2.6,2.6,gold)
        }
    }
}
