import AppKit

extension StoryInk {
    static func riverLight() -> CGImage? {
        drawing(CGSize(width:24,height:30)) { p in
            p.c.setAlpha(0.7)
            p.oval(0,18,6.7,8.8,0x38dbe7)
            p.oval(0,20,5,7.2,0xfffaaf)
            p.c.setAlpha(1)
            p.oval(-1,22,3.5,4,0xffffed)
            for x: CGFloat in [-1,1] { p.line(x*2,12,x*4.5,4,1.6,0x75feec) }
        }
    }
}

extension PostalMotion {
    func shoal(_ anchor: CALayer, panel: StreetPanel, day: Int, size: CGSize) {
        let lamp = StoryInk.riverLight(), light = DayInk.bloom(0x65ffea).image()
        let site: CGPoint
        switch panel {
        case .market: site = CGPoint(x:0.639,y:0.262)
        case .west: site = CGPoint(x:0.783,y:0.206)
        case .east: site = CGPoint(x:0.543,y:0.194)
        }
        anchor.position = CGPoint(x:size.width*site.x,y:size.height*site.y)
        for i in 0..<5 {
            let phase = CGFloat(i)+CGFloat(day%7)
            let start = CGFloat(i)*2.3
            let group = group(anchor)
            let drift: (CGFloat) -> CGFloat = { t in
                let u = t - start
                return 24*sin(u*0.44+phase)+33*cos(0.26*u)+CGFloat(i-2)*18
            }
            travel(group) { t in
                let u = t-start
                return CGPoint(x:drift(t),y:20+12*sin(1.36*u+phase)+24*sin(0.14*u))
            }
            let pulse: (CGFloat) -> CGFloat = { t in
                let u = t-start
                return PostalPath.ease(u/3)*PostalPath.ease((18-u)/4)*(0.82+0.18*cos(u*1.8+phase))
            }
            move(group,"opacity",pulse)
            move(group,"transform.rotation.z") { t in 0.18*cos(1.36*(t-start)+phase) }
            stamp(group,light,0,3,size:CGSize(width:54,height:54))
            stamp(group,lamp,0,0)
            let ripple = stamp(anchor,light,0,-13,size:CGSize(width:38,height:7))
            move(ripple,"position.x",drift)
            move(ripple,"opacity") { t in pulse(t)*(0.42+0.21*sin(t*4+phase)) }
        }
    }
}
