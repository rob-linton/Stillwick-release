import CoreGraphics

/// Two independent accounts, with a brass magnifier that travels between
/// the reports. Different coloured covers distinguish the two sources.
enum FieldReports {
    static func pair(_ subject: InquirySubject) -> CGImage? {
        StoryInk.drawing(CGSize(width: 92, height: 74)) { p in
            for x: CGFloat in [-20,20] {
                p.c.saveGState()
                p.c.translateBy(x: x, y: 35)
                p.c.rotate(by: -x/225)
                let tone = x < 0 ? 0xb43a2d : 0x22687c
                p.shape([(-19,-31),(19,-31),(19,29),(15,32),(-19,32)],tone)
                p.shape([(-16,-28),(16,-28),(16,28),(-16,28)],p.cream)
                p.line(-8,28,8,28,5,p.ink)
                p.line(-8,28,8,28,3,p.gold)
                p.line(-11,21,11,21,2,tone)
                p.seal(subject.remedy, x: 0, y: 7, radius: 10.4)
                for y: CGFloat in [-8,-12,-16,-20] {
                    p.line(-11,y,y == -20 ? -4 : 11,y,1.5,0x95634b)
                }
                p.flower(9,-20,4.3,tone)
                p.c.restoreGState()
            }
        }
    }

    static func marker() -> CGImage? {
        StoryInk.drawing(CGSize(width: 42, height: 57)) { p in
            p.line(-5,25,-15,5,8,p.ink)
            p.line(-5,25,-15,5,5,0xb93623)
            p.line(-7,23,-15,8,1.4,p.gold)
            p.oval(-15,5,3.5,3.5,p.gold)
            p.c.setAlpha(0.25)
            p.oval(0,35,16,16,0x69ffff)
            p.c.setAlpha(1)
            for (r,w,c): (CGFloat,CGFloat,Int) in [(14,6,p.ink),(14,3,p.gold)] {
                p.c.setLineWidth(w)
                p.c.setStrokeColor(DayPalette.color(c))
                p.c.strokeEllipse(in: CGRect(x: -r, y: 35-r, width: 2*r, height: 2*r))
            }
            p.line(3,45,8,41,2,p.cream)
        }
    }
}
