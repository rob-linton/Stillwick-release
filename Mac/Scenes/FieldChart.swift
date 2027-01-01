import CoreGraphics

/// A pair of slide rules on a teaching frame. Both comparisons use the
/// same scale. Zero is the bare baseline, including two zero readings.
enum FieldChart {
    static func frame(_ subject: InquirySubject) -> CGImage? {
        StoryInk.drawing(CGSize(width: 88, height: 84)) { p in
            for x: CGFloat in [-30,30] {
                p.line(x,3,x,20,7,p.ink)
                p.line(x,3,x,20,4,0xb44a31)
                p.line(x-4,2,x+4,2,3,p.gold)
            }
            p.shape([(-38,8),(-38,70),(-32,75),(32,75),(38,70),(38,8)],0x9c3726)
            p.shape([(-33,13),(-33,69),(33,69),(33,13)],0x113c52)
            for x: CGFloat in [-35,35] {
                for y: CGFloat in [11,70] { p.oval(x,y,2,2,p.gold) }
            }
            for y: CGFloat in [30,41,52,63] {
                p.line(-31,y,31,y,1.2,0x3d7183)
                p.line(-31,y,-27,y,2,p.cream)
            }
            p.seal(subject.remedy, x: 0, y: 73, radius: 10)
            p.line(-31,18,31,18,2,p.cream)
            p.line(-23,10,23,10,1.7,p.gold)
        }
    }

    static func height(_ value: Int, high: Int) -> CGFloat {
        high > 0 ? 44 * CGFloat(value) / CGFloat(high) : 0
    }

    static func column(_ value: Int, high: Int, earlier: Bool) -> CGImage? {
        let y = height(value, high: high)
        return StoryInk.drawing(CGSize(width: 20, height: 46)) { p in
            p.c.clip(to: CGRect(x: -10, y: 0, width: 20, height: y))
            p.shape([(-9,0),(-9,y),(9,y),(9,0)],earlier ? 0xf57844 : 0x44d6b8)
            p.line(-6,0,-6,y,2.8,earlier ? 0xffcb74 : 0x9ffff5)
            p.line(-9,y-1,9,y-1,2,p.cream)
        }
    }

    static func pointer() -> CGImage? {
        StoryInk.drawing(CGSize(width: 16, height: 16)) { p in
            p.shape([(-7,2),(0,15),(7,2)],p.gold)
            p.oval(0,6,2.5,2.5,0xd53723)
        }
    }
}
