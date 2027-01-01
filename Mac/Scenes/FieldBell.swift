import CoreGraphics
import Foundation

/// A hand-cast bell hung from a vermilion gate. Damp both pulls on
/// the village clock, including the return to rest when the table clears.
enum HearingBell {
    static func tilt(_ t: Int) -> CGFloat {
        func pull(_ delay: Int) -> CGFloat {
            let f = min(1, max(0, Double(delay)/142))
            return CGFloat(0.55 * sin(4 * .pi * f) * (1-f) * (1-f))
        }
        return pull(t - 801) - pull(t - 923)
    }

    static func stand(_ subject: InquirySubject) -> CGImage? {
        StoryInk.drawing(CGSize(width: 90, height: 86)) { p in
            for s: CGFloat in [-1,1] {
                let x = s*32
                p.line(x,6,x,68,7,p.ink)
                p.line(x,6,x,68,4.5,0xbc3f24)
                p.line(x-1,16,x-1,62,1.5,0xff8743)
                for y: CGFloat in [9,16,61] { p.line(x-3,y,x+3,y,2,p.gold) }
                p.shape([(x-7,2),(x-4,8),(x+4,8),(x+7,2)],0x1a4363)
                p.line(x,63,s*21,69,3.5,p.ink)
                p.line(x,63,s*21,69,1.4,p.gold)
            }
            p.shape([(-43,80),(-32,76),(32,76),(43,80),(38,69),(-38,69)],0x23576e)
            p.line(-38,71,38,71,2.6,p.gold)
            p.line(-34,76,34,76,1.6,0x74dcdd)
            p.seal(subject.remedy, x: 0, y: 75, radius: 9.5)
        }
    }

    static func bronze() -> CGImage? {
        StoryInk.drawing(CGSize(width: 50, height: 64)) { p in
            p.line(0,60,0,5,4,p.ink)
            p.line(0,57,0,6,1.7,p.gold)
            p.oval(0,7,6,6,p.ink)
            p.oval(0,7,4.7,4.7,0xcd3931)
            p.oval(-1,9,2,1.2,p.cream)
            p.shape([(-22,14),(-16,25),(-13,45),(-8,53),(0,57),(8,53),
                     (13,45),(16,25),(22,14)],0x884227)
            p.shape([(-21,17),(-16,27),(-12,46),(-8,52),(1,55),(8,44),(9,27),(13,17)],0xe08c2f)
            p.line(-8,43,-11,28,4,p.gold)
            p.line(-8,41,-9,35,2,p.cream)
            p.line(-11,47,11,47,2.6,p.gold)
            p.flower(2,34,7,0xb04628)
            p.oval(2,34,3,3,p.cream)
            for y: CGFloat in [15,21] {
                let w: CGFloat = y == 15 ? 22 : 18
                p.line(-w,y,w,y,5,p.ink)
                p.line(-w,y,w,y,3,p.gold)
                p.line(-w+2,y,0,y,1.6,p.cream)
            }
        }
    }
}
