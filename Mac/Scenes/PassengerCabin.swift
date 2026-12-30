import CoreGraphics

extension StoryInk {
    @MainActor static func passengerCabin(accent: Int) -> CGImage? {
        drawing(CGSize(width: 160, height: 126)) { p in
            for side: CGFloat in [-1,1] {
                for x: CGFloat in [24,53] {
                    let u = x * side
                    p.line(u,123,u*0.86,38,2.7,p.ink)
                    p.line(u-0.6,123,u*0.86-0.6,38,1,p.gold)
                    p.line(u,115,-u*0.3,46,1.3,0x77432e)
                }
                p.line(side*53,112,side*24,93,1.5,0x773432)
                p.line(side*24,93,0,88,1.5,0x773432)
                for (x,y,shade): (CGFloat,CGFloat,Int) in [(44,105,0xe94244),(33,98,0xffb324),
                                                           (21,92,0x22a495),(9,90,0xff7441)] {
                    let u = x * side
                    p.shape([(u-5,y-1),(u+5,y+1),(u-2,y-12)],shade)
                    p.line(u-3,y-3,u+3,y-2,1.1,p.cream)
                }
            }
            p.line(-69,37,-37,37,8,p.ink)
            p.line(-69,38,-37,38,4,p.gold)
            p.line(-56,38,-56,76,3.2,p.ink)
            p.line(-56,39,-56,76,1.4,p.gold)
            p.oval(-56,77,3,3,p.ink)
            p.oval(-56,78,2,2,p.gold)
            // Scalloped glass, timber uprights and the little arched roof.
            p.shape([(-42,39),(-37,66),(28,66),(35,39)],0x532b35)
            for i in -2...2 {
                let x = CGFloat(i) * 13 - 5
                p.oval(x,55,5.5,7,0xfee374)
                p.line(x,44,x,55,10,0xffca63)
                p.line(x,44,x,53,7,0x176475)
                p.line(x-2,50,x+2,55,1.5,0x92ece0)
                p.line(x-6,42,x-6,61,1.4,p.gold)
            }
            p.shape([(-46,59),(-32,67),(-23,72),(15,72),(25,66),(39,60),(33,57),(-36,57)],0x284466)
            for x in stride(from: -28, through: 20, by: 8) {
                p.line(CGFloat(x)*0.72,69,CGFloat(x),60,1.9,0x72c4cd)
            }
            p.line(-21,72,16,72,2.6,p.gold)
            p.line(-42,59,36,59,2.7,p.gold)
            p.line(-44,60,37,60,1,p.cream)
            // A returning wave from the open bow. Keep the household
            // ribbon with the case, even when the traveller has left.
            p.oval(44,54,7,8,p.ink)
            p.oval(44,54,6,7,0x499399)
            p.line(48,54,54,57,5,p.ink)
            p.line(54,57,56,63,4,p.ink)
            p.line(48,54,54,57,3.6,0x56b6b6)
            p.line(54,57,56,63,2.8,p.cream)
            p.oval(56,64,1.9,2.2,0xffd8aa)
            p.oval(44,64,6,7,p.ink)
            p.oval(45,63,4,4.5,0xffd5a3)
            p.oval(47,63,0.9,1.2,p.ink)
            p.oval(42,67,4.5,3.2,p.ink)
            p.oval(44,69,6,4,p.ink)
            p.oval(44,69,5.4,3.2,0xca7030)
            p.line(38,67,52,67,2.1,p.ink)
            p.line(38,67.6,52,67.6,1.3,p.gold)
            p.line(39,59,47,57,2.1,0xe84134)
            p.shape([(37,36),(37,52),(52,52),(52,36)],0xbf6635)
            p.line(40,38,40,52,2,p.gold)
            if let pin = FamilyPin.paint(accent) { p.c.draw(pin, in: CGRect(x: 40, y: 38, width: 12, height: 19)) }
            p.shape([(-59,46),(-27,40),(34,40),(61,51),(52,26),(37,16),(-32,16),(-52,28)],0xb03b28)
            p.shape([(-50,29),(50,28),(36,15),(-29,15)],0x692f34)
            for x: CGFloat in [-36,-18,0,18,36] {
                p.oval(x,32,5.3,5.3,p.ink)
                p.oval(x,32,4,4,p.gold)
                p.oval(x,32,2.7,2.7,0x2d677e)
                p.oval(x-1,33,1,1,p.cream)
            }
            for side: CGFloat in [-1,1] {
                p.line(31*side,41,58*side,47,3,p.gold)
                p.line(48*side,44,34*side,19,3,p.gold)
                p.line(50*side,44,36*side,19,1,p.cream)
            }
            p.line(-32,41,34,41,3,p.gold)
            p.line(-36,21,36,21,2.4,p.gold)
            p.line(-28,15,31,15,2,p.gold)
            p.oval(60,50,5,5,p.ink)
            p.oval(60,51,3.8,3.8,p.gold)
            p.oval(59,52,2.2,2.2,p.cream)
        }
    }

    static func propeller() -> CGImage? {
        drawing(CGSize(width: 66,height: 66)) { p in
            p.c.translateBy(x: 0, y: 33)
            for _ in 0..<3 {
                p.shape([(0,1),(-6,21),(-5,28),(0,31),(5,29),(8,23),(7,18)],0xf39a30)
                p.line(1,10,3,28,2.2,p.cream)
                p.line(-4,24,6,24,3,0xd64c31)
                p.c.rotate(by: .pi * 2 / 3)
            }
            p.oval(0,0,7,7,p.ink)
            p.oval(0,0,5,5,p.gold)
        }
    }

    static func windSock() -> CGImage? {
        drawing(CGSize(width: 44,height: 24)) { p in
            p.shape([(21,20),(5,18),(-6,13),(-21,15),(-13,8),(-20,2),(-6,2),(6,7),(21,8)],0xdc2c41)
            p.line(20,18,6,16,1.5,p.cream)
            p.line(6,16,-7,11,1.5,p.cream)
            p.oval(10,13,3,3,p.gold)
        }
    }

    static func pendant() -> CGImage? {
        drawing(CGSize(width: 20,height: 36)) { p in
            p.line(0,1,0,36,2,p.ink)
            p.oval(0,14,7,9,p.ink)
            p.oval(0,14,5.5,7.5,0xff7932)
            p.oval(-1,14,3.8,6,p.cream)
            for y: CGFloat in [6,22] { p.line(-4,y,4,y,2,p.gold) }
        }
    }
}
