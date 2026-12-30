import CoreGraphics
import Foundation

extension StoryInk {
    func pot() {
        shape([(35,1),(30,23),(78,23),(73,1)],0x913339)
        shape([(36,2),(32,22),(67,22),(64,2)],0xde6340)
        line(38,6,71,6,2,gold)
        oval(54,24,24,6,ink)
        for (x,y,color) in [(34,39,0xffc649), (69,48,0xf45175), (51,56,0xffb397),
                            (47,36,0xf64458), (58,41,0xffde90)] {
            let u = CGFloat(x), v = CGFloat(y)
            line(52,23,u,v,3.5,0x274734)
            line(52,23,u,v,1.4,0x83bc43)
            for s: CGFloat in [-1,1] {
                let a = (u + 52)/2, b = (v + 25)/2
                line(a,b,a+8*s,b+5,6,0x165b41)
                line(a,b+2,a+8*s,b+6,2.5,0x83bc43)
            }
            flower(u,v,8,color)
        }
        line(29,22,79,22,8,ink)
        line(29,22,79,22,5.9,0xe97943)
        line(30,24,78,24,2.2,cream)
        flower(54,13,5.5,cream)
    }

    func shopClock() {
        let brass = 0xca702a, teal = 0x164952
        // A clockmaker's wheeled display. The open face and enamel
        // dial stay still. A single brass pendulum moves under glass.
        for x: CGFloat in [60,123] {
            oval(x,9,9,9,ink)
            oval(x,9,7,7,brass)
            oval(x,9,4,4,gold)
            oval(x,9,2,2,cream)
        }
        shape([(47,14),(47,147),(136,147),(136,14)],teal)
        shape([(56,27),(56,137),(127,137),(127,27)],0x35263f)
        line(49,19,134,19,4,gold)
        for x: CGFloat in [51,132] {
            line(x,22,x,144,4,brass)
            line(x-1,28,x-1,140,1.5,cream)
        }
        for x: CGFloat in [69,115] {
            line(x,47,x,91,1.9,gold)
            line(x,44,x,55,8,brass)
            line(x-1,44,x-1,55,2.7,gold)
        }
        shape([(41,140),(46,150),(59,154),(92,175),(124,154),(137,150),(142,140)],0xb93943)
        line(46,142,137,142,4,gold)
        line(59,154,92,172,2,cream)
        line(92,172,125,154,2,gold)
        flower(92,156,8,cream)
        for (radius,tone) in [(34,ink),(32,brass),(30,gold),(27,cream)] {
            oval(92,108,CGFloat(radius),CGFloat(radius),tone)
        }
        for i in 0...11 {
            let a = CGFloat(i) * .pi/6
            let x = 92+22*cos(a), y = 108+22*sin(a)
            oval(x,y,2,2,teal)
        }
        line(92,108,80,117,3,ink)
        line(92,108,108,121,2,ink)
        flower(92,108,4.3,0xf44439)
    }
}
