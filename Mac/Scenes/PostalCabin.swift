import CoreGraphics

extension StoryInk {
    func cabin(_ enamel: [Int]) {
        let glass = CGMutablePath()
        glass.move(to:CGPoint(x:-22,y:35))
        glass.addCurve(to:CGPoint(x:55,y:37), control1:CGPoint(x:-24,y:96),control2:CGPoint(x:56,y:106))
        glass.closeSubpath()
        wash(glass,Self.crystal)
        // Pilot, copper goggles and the tip of a scarf.
        oval(28,59,9,8,ink)
        shape([(30,64),(38,60),(40,57),(36,55),(34,51),(28,51)],0xd48444)
        oval(26,63,8.8,4.2,0x7c3134)
        line(20,62,38,63,2.4,ink)
        eyelet(33,62,2.8)
        burnish(26,59,3.8,3.6,Self.gilt)
        shape([(13,39),(20,50),(24,54),(30,53),(31,48),(44,44),(44,39)],0x202345)
        line(22,52,32,53,2.8,0xfb5036)
        line(22,52,13,48,1.4,0xffac45)
        pipe(10,37,13,72,2.4)
        pipe(-10,37,-3,71,2.5)
        pipe(47,38,44,64,2.4)
        line(-4,55,2,64,2.3,cream)
        line(-2,51,5,61,0.9,cream)
        line(16,56,20,61,1.3,cream)
        pipe(-23,42,53,45,2.1)
        // Pagoda sunshade.
        let awning = CGMutablePath()
        awning.move(to:CGPoint(x:-27,y:65))
        awning.addQuadCurve(to:CGPoint(x:14,y:86),control:CGPoint(x:-7,y:67))
        awning.addQuadCurve(to:CGPoint(x:51,y:69),control:CGPoint(x:30,y:69))
        awning.addQuadCurve(to:CGPoint(x:-27,y:65),control:CGPoint(x:20,y:75))
        wash(awning,enamel)
        for i in -2...2 { line(14,83,14+CGFloat(i)*12,72,0.86,gold) }
        pipe(-27,65,8,71,1.9)
        pipe(8,71,51,69,1.9)
        pipe(14,85,14,91,1.7)
        eyelet(14,89,3.6)
        eyelet(-27,66,2.6)
        eyelet(51,69,2.6)
    }
}
