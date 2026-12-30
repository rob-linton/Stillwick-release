import CoreGraphics

extension StoryInk {
    static func postHull(_ freight: Bool) -> CGImage? {
        drawing(CGSize(width:224,height:108)) { p in
            let enamel = freight ? marine : scarlet
            // Swept tail, drive shaft and two raised funnels.
            p.shape([(-74,39),(-101,63),(-82,62),(-50,39)],freight ? 0x148e96 : 0xe93335)
            p.pipe(-97,62,-78,60,2.1)
            p.line(-90,58,-68,45,1.55,p.cream)
            p.pipe(-100,41,-58,30,5)
            p.pipe(-78,38,-67,77,2)
            p.eyelet(-67,77,3)
            p.funnel(-60,29)
            p.funnel(-38,44)
            p.cabin(enamel)
            // Rolled iron prow and copper trim.
            let hull = CGMutablePath()
            hull.move(to:CGPoint(x:-80,y:44))
            hull.addCurve(to:CGPoint(x:81,y:48),control1:CGPoint(x:-28,y:29),control2:CGPoint(x:44,y:33))
            hull.addCurve(to:CGPoint(x:-62,y:22),control1:CGPoint(x:59,y:-12),control2:CGPoint(x:-38,y:4))
            hull.addQuadCurve(to:CGPoint(x:-80,y:44),control:CGPoint(x:-73,y:35))
            p.wash(hull,enamel,edge:2.1)
            for n in -6...6 {
                let x = CGFloat(n)*11
                let y = 13 + 0.0036*x*x
                p.line(x,y,x+2,y+13,0.65,0x4c2434)
                p.eyelet(x,y+1,1.35)
            }
            for i in -8..<8 {
                let x = CGFloat(i)*10
                func waist(_ u: CGFloat) -> CGFloat { 9.3+0.0029*u*u+0.00000032*u*u*u*u }
                p.pipe(x+1,waist(x+1),x+10,waist(x+10),1.9)
                func rail(_ u: CGFloat) -> CGFloat { 35+0.00164*u*u+u*0.022 }
                p.pipe(x,rail(x),x+10,rail(x+10),3.0)
            }
            p.pipe(-38,8,37,8,3)
            for x: CGFloat in [-52,-38,17,53] {
                let y = 25.5+x*x*0.0019
                p.burnish(x,y,6.5,6.6,gilt)
                p.burnish(x,y,4,4,crystal)
                p.oval(x-1,y+1,1.5,1.5,p.cream)
            }
            p.c.saveGState()
            p.c.translateBy(x:35,y:27)
            p.c.rotate(by:0.10)
            p.letter(0,0,10.6)
            p.c.restoreGState()
            p.pipe(55,23,71,49,2.4)
            p.pipe(70,48,69,61,2.3)
            p.pipe(71,49,87,57,2.7)
            p.burnish(89,57,7,7,gilt)
            p.burnish(89,57,4.5,4.5,marine)
            p.oval(88,58,2.5,2.5,0xa3ffff)
            p.eyelet(69,61,3.3)
            p.burnish(0,5,7,4,gilt)
            p.eyelet(0,4,2.5)
        }
    }

    private func funnel(_ x: CGFloat, _ n: CGFloat) {
        let shaft = CGRect(x:x-7,y:33,width:14,height:n)
        wash(CGPath(roundedRect:shaft,cornerWidth:3,cornerHeight:3,transform:nil),Self.gilt,across:true)
        let end = shaft.maxY
        shape([(x-6,end-4),(x-11,end+8),(x+10,end+8),(x+6,end-4)],0xbe6127)
        pipe(x-7,end-5,x+7,end-5,3)
        burnish(x,end+8,12,4,Self.gilt)
        oval(x,end+8,9,2.1,ink)
        line(x-4,end-1,x-5,end+3,1.4,cream)
        line(x-4,42,x-4,end-9,1.0,cream)
    }
}
