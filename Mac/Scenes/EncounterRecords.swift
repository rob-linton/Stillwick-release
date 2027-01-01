import CoreGraphics

/// A book held open on a small inclined stand. The glass is clear
/// through its centre so the brass border travels over the same ink.
enum EncounterRecords {
    static let book = CGSize(width: 84, height: 64)
    static let glass = CGSize(width: 38, height: 44)

    static func volume(_ policy: CouncilPolicy?) -> CGImage? {
        StoryInk.drawing(book) { p in
            p.line(-22,3,22,3,5,p.ink)
            p.line(-20,5,20,5,2.5,p.gold)
            p.shape([(-30,6),(-11,19),(11,19),(30,6)],0x923738)
            p.shape([(-40,10),(-38,57),(-19,59),(0,55),(16,59),(38,56),(40,10),(0,7)],0x9d3040)
            p.shape([(-36,13),(-35,58),(-16,61),(0,57),(18,61),(35,58),(36,13),(0,9)],0xe6b468)
            for side: CGFloat in [-1,1] {
                p.shape([(side,14),(side,56),(17*side,61),(34*side,58),
                         (35*side,16),(17*side,18)],p.cream)
                p.line(side*6,52,side*29,55,2,0xd64b31)
                p.line(side*6,22,side*28,24,1.6,0x96624f)
                for x: CGFloat in [11,27] {
                    p.line(side*x,11,side*x,17,3.5,p.ink)
                    p.line(side*x,11,side*x,16,1.8,p.gold)
                }
            }
            p.seal(policy, x: -17, y: 38, radius: 10)
            // Columns of the register are decorative, not a vote count.
            for y: CGFloat in [29,34,39,44,49] {
                p.line(7,y,28,y+1,1.3,0x785649)
            }
            for x: CGFloat in [7,17,28] { p.line(x,29,x,49,1.5,p.jade) }
            p.shape([(-4,17),(3,17),(4,2),(0,6),(-4,2)],0x167e88)
            for x: CGFloat in [-32,32] {
                p.oval(x,13,4,4,p.ink)
                p.oval(x,13,3,3,p.gold)
                p.oval(x-0.5,14,1.6,1.1,p.cream)
            }
        }
    }

    static func lens() -> CGImage? {
        StoryInk.drawing(glass) { p in
            p.line(0,4,0,13,7,p.ink)
            p.line(0,5,0,13,4,0xb53534)
            p.line(-2,5,2,5,2.5,p.gold)
            p.c.setLineWidth(5.5)
            p.c.setStrokeColor(DayPalette.color(p.ink))
            p.c.strokeEllipse(in: CGRect(x: -14, y: 12, width: 28, height: 28))
            p.c.setLineWidth(3.3)
            p.c.setStrokeColor(DayPalette.color(p.gold))
            p.c.strokeEllipse(in: CGRect(x: -14, y: 12, width: 28, height: 28))
            p.c.setAlpha(0.22)
            p.oval(0,26,12,12,0x2ec6ea)
            p.c.setAlpha(0.88)
            p.line(-9,29,-4,35,2.7,0xffffff)
            p.line(5,18,8,21,1.8,0xffffff)
            p.oval(-8,37,2.6,1.5,p.cream)
        }
    }
}
