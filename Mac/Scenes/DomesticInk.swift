import CoreGraphics

/// Separate transparent drawings in the coordinate system of one room.
/// The panes and timbers of the painted building stay in front of the cast.
enum DomesticInk {
    static func silhouette(small: Bool) -> CGImage? {
        StoryInk.drawing(CGSize(width: 36, height: 52), density: 3) { p in
            let ink = 0x48223a, warm = 0x743437
            p.c.setFillColor(DayPalette.color(ink))
            p.c.move(to: CGPoint(x: -15, y: 0))
            p.c.addCurve(to: CGPoint(x: -6, y: 29), control1: CGPoint(x: -11, y: 10),
                         control2: CGPoint(x: -16, y: 23))
            p.c.addLine(to: CGPoint(x: 3, y: 29))
            p.c.addCurve(to: CGPoint(x: 12, y: 0), control1: CGPoint(x: 12, y: 24),
                         control2: CGPoint(x: 9, y: 14))
            p.c.fillPath()
            p.oval(-1, 36, 9, 10, ink)
            p.oval(3, 33, 5.4, 6, ink)
            p.shape([(6,39), (11,34), (7,33)], ink)
            if small {
                p.oval(-9, 38, 5, 4, ink)
                p.shape([(-10,38),(-17,27),(-8,31)], ink)
            } else {
                p.oval(-7, 44, 6, 6, ink)
                p.line(-14, 46, -3, 41, 1.7, warm)
            }
            p.line(-5, 26, 6, 21, 2, warm)
            p.line(5, 21, 0, 10, 1.4, warm)
            p.line(7, 22, 11, 14, 5, ink)
            p.line(11, 14, 16, 19, 4.5, ink)
        }
    }

    static func drape(_ dye: Int) -> CGImage? {
        StoryInk.drawing(CGSize(width: 40, height: 64), density: 3) { p in
            p.shape([(-20,64),(20,64),(13,45),(8,29),(13,14),(17,3),(-20,1)], 0x4a2b40)
            p.shape([(-20,64),(18,64),(11,45),(6,29),(10,14),(14,4),(-20,3)], dye)
            p.shape([(-11,64),(-8,64),(-3,29),(-12,3),(-17,3),(-6,29)], 0x562f49)
            p.line(12,62,2,29,1,0xf9ce86)
            p.line(2,29,9,4,1,0xf9ce86)
            p.line(-20,25,7,31,2,0xf8ae50)
            p.line(-20,8,12,10,1.5,0xfcd586)
            p.oval(4,29,2,2,0xffebc0)
        }
    }

    static func washing() -> CGImage? {
        StoryInk.drawing(CGSize(width: 144, height: 44), density: 3) { p in
            p.c.setStrokeColor(DayPalette.color(0x453736))
            p.c.setLineWidth(1.7)
            p.c.move(to: CGPoint(x: -72,y: 43))
            p.c.addQuadCurve(to: CGPoint(x: 72,y: 43), control: CGPoint(x: 0,y: 18))
            p.c.strokePath()
            for x: CGFloat in [-69,69] {
                p.oval(x,41,3.5,3.5,0x563848)
                p.oval(x,41,2.5,2.5,0xeebe6a)
                p.oval(x-1,42,1,1,0xfff9b9)
            }
            for (i, x) in [-52,-26,1,27,50].enumerated() {
                let y = CGFloat(30 + x*x/416)
                let color = [0xe59773,0xffffe6,0x386a89,0xf9dba5,0xc9574b][i]
                p.c.saveGState()
                p.c.translateBy(x: CGFloat(x), y: y)
                p.c.rotate(by: CGFloat(x)/192)
                if i.isMultiple(of: 2) {
                    p.shape([(-7,0),(7,0),(12,-4),(10,-13),(7,-12),(7,-22),(-8,-22),
                             (-7,-12),(-11,-14),(-13,-4)], color)
                    p.shape([(-7,-6),(-3,-21),(-8,-22)],0x865260)
                    p.line(-6,-19,6,-19,1.5,0xffda84)
                    p.line(-4,0,2,-9,1.5,0xffda84)
                    p.line(4,0,-4,-12,1.5,0xffda84)
                } else {
                    p.shape([(-9,0),(9,0),(8,-25),(2,-26),(-10,-24)], color)
                    p.shape([(1,0),(-3,-24),(3,-25)],0xe1c8a1)
                    p.line(-8,-21,7,-22,1.5,0x6b8d8d)
                }
                p.line(-6,2,-6,-3,1.6,0x955238)
                p.line(6,2,6,-3,1.6,0x955238)
                p.c.restoreGState()
            }
        }
    }
}
