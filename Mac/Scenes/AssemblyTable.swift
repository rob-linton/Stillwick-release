import CoreGraphics

/// A lacquered table with a street plan, brass markers and steaming tea.
enum AssemblyTable {
    static let size = CGSize(width: 152, height: 125)

    static func drawing(_ policy: CouncilPolicy?) -> CGImage? {
        StoryInk.drawing(size) { pen in
            for x: CGFloat in [-46,46] {
                pen.line(x,7,x,67,14,pen.ink)
                pen.line(x,7,x,67,10,0x963a2f)
                pen.line(x-3,9,x-3,67,2,0xf3874a)
                for y: CGFloat in [4,15,46] {
                    pen.line(x-6,y,x+6,y,5,pen.ink)
                    pen.line(x-5,y,x+5,y,3,pen.gold)
                }
            }
            pen.line(-46,34,46,34,6,pen.ink)
            pen.line(-46,35,46,35,2,0xe7753c)
            pen.shape([(-65,77),(-62,52),(62,52),(65,77)], 0x923835)
            pen.line(-61,55,61,55,1.6,pen.gold)
            pen.line(-62,67,62,67,3,0x5f2435)
            pen.line(-60,63,59,63,1.6,0xd95f32)
            pen.shape([(-72,73),(-61,92),(61,92),(72,73)], 0xf18748)
            pen.line(-69,72,69,72,7,pen.ink)
            pen.line(-69,73,69,73,3,pen.gold)
            pen.shape([(-41,88),(41,88),(37,49),(32,41),(-32,41),(-38,47)], 0x175269)
            pen.shape([(-40,89),(40,89),(37,74),(-40,74)], 0x218692)
            pen.line(-35,48,35,48,1.4,pen.gold)
            pen.line(-36,67,36,67,2.8,0x173953)
            for s: CGFloat in [-1,1] {
                pen.line(s*34,72,s*32,66,2,pen.cream)
                pen.oval(s*46,57,3.6,3.6,pen.ink)
                pen.oval(s*46,57,2.6,2.6,pen.gold)
                pen.oval(s*46-1,58,1,1,pen.cream)
                for i in 0..<6 {
                    let x = s * (12 + CGFloat(i)*4)
                    pen.line(x,45,x+1,40,1.5,0x9acfd1)
                }
                pen.line(s*33,72,s*31,48,1.6,pen.gold)
                pen.flower(s*22,58,6,0xfd7551)
            }
            pen.seal(policy, x: 0, y: 56, radius: 14)
            pen.shape([(-33,90),(34,89),(29,76),(-27,77)], pen.cream)
            pen.line(-17,79,17,87,2,0x6fb7b1)
            for x: CGFloat in [-30,31] {
                pen.line(x-3,77,x+2,90,5.5,pen.ink)
                pen.line(x-3,77,x+2,90,4,pen.gold)
                pen.line(x-3,79,x,87,1.5,pen.cream)
            }
            pen.line(-2,79,20,80,1,0xb8854f)
            for (x,y) in [(-18,83),(-3,86),(14,81)] {
                pen.oval(CGFloat(x),CGFloat(y),3.5,2.4,pen.ink)
                pen.oval(CGFloat(x),CGFloat(y+1),2.7,2.4,0xc74137)
                pen.oval(CGFloat(x-1),CGFloat(y+2),1,1,pen.cream)
            }
            for x: CGFloat in [-45,45] {
                pen.oval(x,83,9,3,pen.ink)
                pen.oval(x,84,8,2,pen.cream)
                pen.shape([(x-5,84),(x-7,96),(x+7,96),(x+5,84)], pen.cream)
                pen.line(x-5,90,x+5,90,2,0x136387)
                pen.oval(x,96,6,2,0x953c21)
            }
        }
    }

    static func steam() -> CGImage? {
        StoryInk.drawing(CGSize(width: 16, height: 30)) { pen in
            pen.c.setStrokeColor(DayPalette.color(0xffefd1))
            pen.c.setLineWidth(2.2)
            pen.c.move(to: CGPoint(x: 0, y: 1))
            pen.c.addCurve(to: CGPoint(x: 2, y: 26), control1: CGPoint(x: -12, y: 9),
                           control2: CGPoint(x: 13, y: 13))
            pen.c.strokePath()
        }
    }
}
