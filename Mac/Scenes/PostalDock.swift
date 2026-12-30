import CoreGraphics

extension StoryInk {
    /// A quayside platform with a small davit. Keep the wheel and cargo
    /// separate so the counterweight can spin through the change of hands.
    static func gantry() -> CGImage? {
        drawing(CGSize(width:142,height:114)) { p in
            p.c.saveGState()
            p.c.setAlpha(0.35)
            p.oval(0,3,59,3,0x361f2d)
            p.c.restoreGState()
            for x: CGFloat in [-36,31] {
                p.shape([(x-6,11),(x-10,2),(x+10,2),(x+6,11)],0x793d32)
                p.pipe(x-10,3,x+10,3,2)
                p.eyelet(x,9,2.7)
            }
            p.shape([(-54,11),(-59,21),(54,21),(51,11)],0x784035)
            p.pipe(-57,21,53,21,3)
            p.pipe(-51,11,51,11,2)
            for x in -4...4 { p.eyelet(CGFloat(x)*10,15,1.7) }
            p.pipe(-56,21,-56,93,6.4)
            p.pipe(-52,91,-15,77,4.2)
            p.pipe(-54,38,-17,77,2.8)
            p.pipe(-56,58,-33,83,1.3)
            p.line(-56,105,-14,78,1.6,p.ink)
            p.eyelet(-56,105,3.1)
            p.eyelet(-15,78,6.3)
            p.pipe(-55,68,-16,72,1.2)
            p.line(-15,72,-15,63,2.4,p.ink)
            p.burnish(-15,62,3,3,gilt)
            p.burnish(-48,32,17,17,gilt)
            p.shape([(41,21),(41,55),(48,55),(50,21)],0x9b492c)
            p.eyelet(45,58,5)
            p.shape([(38,60),(45,65),(52,60),(50,50),(41,50)],0xe63530)
            p.pipe(39,60,51,60,1.6)
            p.oval(45,56,3,3,p.cream)
            p.pipe(24,21,45,38,1.4)
        }
    }

    static func postalLoad(_ freight: Bool) -> CGImage? {
        drawing(CGSize(width:64,height:46)) { p in
            // Hook eye at y=41. The lower seam rests at y=5.
            p.burnish(0,40,4.4,4.6,gilt)
            p.oval(0,40,2,2,p.ink)
            if freight {
                p.pipe(-22,28,0,39,1.5)
                p.pipe(22,28,0,39,1.5)
                p.shape([(-25,5),(-25,28),(25,28),(25,5)],0xa8582a)
                for j: CGFloat in [10,17,24] {
                    p.line(-24,j,24,j,4.6,0xe99841)
                    p.line(-24,j+2,24,j+2,1.3,0xffdf86)
                }
                for x: CGFloat in [-18,18] { p.pipe(x,6,x,28,3.4) }
                p.letter(0,17,9.2)
            } else {
                let silk = CGMutablePath()
                silk.move(to:CGPoint(x:-6,y:32))
                silk.addCurve(to:CGPoint(x:0,y:5),control1:CGPoint(x:-11,y:30),control2:CGPoint(x:-34,y:4))
                silk.addCurve(to:CGPoint(x:6,y:32),control1:CGPoint(x:37,y:4),control2:CGPoint(x:10,y:29))
                silk.closeSubpath()
                p.wash(silk,scarlet)
                p.shape([(-6,31),(-11,39),(-5,38),(0,36),(11,39),(6,31)],0xee5935)
                p.pipe(-6,32,6,32,2.3)
                p.line(-5,31,-12,19,1.3,p.cream)
                p.letter(0,18,9)
            }
        }
    }
}
