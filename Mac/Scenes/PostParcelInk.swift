import CoreGraphics
import Foundation

/// The owner of a letter and the owner of the eventual gift may differ.
/// Draw the goods that answer the request, anchored below the lifting knot.
extension StoryInk {
    static func package(_ goal: AmbitionKind) -> CGImage? {
        drawing(CGSize(width: 48, height: 48), density: 3) { p in
            let ink = p.ink, cream = p.cream, gold = p.gold, jade = p.jade
            for x: CGFloat in [-12,12] {
                p.line(x,23,x/3,39,3.5,ink)
                p.line(x,23,x/3,39,1.6,gold)
            }
            p.line(-4,38,4,38,4.5,ink)
            p.line(-4,38,4,38,2.5,cream)
            switch goal {
            case .tackle:
                p.shape([(-19,6),(-20,22),(18,22),(19,6)],jade)
                p.shape([(-21,20),(-18,27),(17,27),(21,20)],0xd54e31)
                p.line(-16,24,16,24,1.7,cream)
                p.line(-16,9,16,9,1.5,gold)
                for x: CGFloat in [-11,11] {
                    p.line(x,25,x,17,5,ink)
                    p.oval(x,18,2,2,gold)
                }
                // A red cork, spare spool and bound tip.
                p.line(-1,12,21,37,3,ink)
                p.line(0,13,21,37,1.35,gold)
                p.line(21,37,19,22,1.1,ink)
                p.oval(19,27,3.2,4.4,ink)
                p.oval(19,27,2.6,3.7,0xe33f48)
                p.oval(19,25,2.5,2.3,cream)
                p.oval(-1,14,6.6,6.6,ink)
                p.oval(-1,14,5.4,5.4,gold)
                p.oval(-1,14,2.7,2.7,ink)
            case .garden:
                for x: CGFloat in [-11,0,11] {
                    let y: CGFloat = x == 0 ? 30 : 24
                    p.line(0,14,x,y,4,0x305c4b)
                    p.flower(x,y,7,x == 0 ? cream : 0xff5e77)
                }
                p.shape([(-10,5),(-16,18),(16,18),(10,5)],0xbe5137)
                p.line(-15,17,15,17,3,gold)
            case .concert:
                p.shape([(-14,4),(-16,26),(13,30),(17,7)],cream)
                for y: CGFloat in [12,16,20,24] { p.line(-12,y-2,12,y+2,0.8,0xb96c45) }
                p.line(-5,13,-5,21,2,ink)
                p.line(7,15,7,23,2,ink)
                p.line(-5,21,7,23,3,ink)
                for x: CGFloat in [-7,5] { p.oval(x,x < 0 ? 13 : 15,3.8,2.9,ink) }
            case .teach, .learn:
                let cover = goal == .teach ? 0x962846 : jade
                p.shape([(-16,7),(-16,27),(13,30),(17,10)],cream)
                p.shape([(-16,4),(-16,24),(14,27),(17,7)],cover)
                p.line(-11,6,-11,24,1.6,gold)
                p.flower(3,15,6,cream)
                p.line(12,6,19,32,3.8,ink)
                p.line(12,7,19,30,2,gold)
            case .reunion:
                p.letter(-6,21)
                p.letter(6,13,seal:jade)
                p.flower(9,26,7.5,0xff8188)
            case .bench:
                p.shape([(-20,5),(-19,24),(19,24),(20,5)],0x97552d)
                p.line(-18,12,18,12,2,gold)
                p.line(-12,14,11,31,4,ink)
                p.line(-12,14,11,31,2,cream)
                p.line(5,34,15,23,7,ink)
                p.line(5,34,15,23,4,0xa3bac2)
            case .care:
                p.shape([(-17,5),(-19,22),(-16,27),(16,27),(19,22),(17,5)],jade)
                p.line(-15,23,15,23,1.5,gold)
                p.oval(0,15,8,8,cream)
                p.line(0,11,0,19,3,jade)
                p.line(-4,15,4,15,3,jade)
            }
        }
    }
}
