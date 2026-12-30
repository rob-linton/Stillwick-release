import AppKit

extension StoryInk {
    /// A station clock with an enamel dial, fluted case and glazed
    /// pendulum window. Hands and bob have separate pivots.
    func townClock(_ art: PlaceInk) {
        panel(-31,1,62,11,Self.marine)
        panel(-27,11,54,9,art.bronze)
        panel(-20,20,40,46,Self.marine)
        for x: CGFloat in [-11,0,11] { pipe(x,26,x,59,2.7) }
        panel(-25,65,50,81,art.wood)
        panel(-21,67,42,74,[0x244357,0x102335,0x1f2732],radius:12)
        for s: CGFloat in [-1,1] {
            panel(s*24-4,69,8,83,art.bronze)
            panel(s*24-6,131,12,10,Self.marine)
            if art.step >= 2 {
                arch(s*25,140,s*47,154,s*37,174,5,ink)
                arch(s*25,140,s*47,154,s*37,174,2.8,gold)
            }
        }
        for y: CGFloat in [61,142] { panel(-32,y,64,9,art.bronze) }
        if art.step == 1 { return }
        panel(-17,227,34,8,art.bronze)
        eyelet(0,242,10)
        eyelet(0,254,4)
        burnish(0,190,47,47,Self.marine)
        burnish(0,190,43,43,art.bronze)
        burnish(0,190,38,38,[0xb98248,0xffec9f,0xfffee4,0xfbd386])
        if !art.done { return }
        for n in 0..<12 {
            let a = CGFloat(n)*CGFloat.pi/6, x = sin(a), y = cos(a)
            let long = n.isMultiple(of:3)
            let r: CGFloat = long ? 23 : 29
            line(x*r,190+y*r,34*x,190+34*y,long ? 4.4 : 2.3,long ? 0x8c2f2d : ink)
            oval(x*36,190+y*36,0.8,0.8,ink)
        }
        oval(0,190,19,19,0xfce6ac)
        flower(0,190,12,0xffb452)
        if art.wear == 3 {
            line(37,192,19,199,1.2,ink)
            line(19,199,23,212,1,ink)
            line(19,199,12,198,1,ink)
        }
    }

    static func hand(long: Bool) -> CGImage? {
        drawing(.init(width:18,height:42)) { p in
            let v: CGFloat = long ? 37 : 30, w: CGFloat = long ? 2 : 4
            p.shape([(0,v),(-w,v-7),(-1,7),(0,1),(1,7),(w,v-7)],long ? p.ink : 0x134758)
            p.eyelet(0,7,3)
        }
    }
}

extension PostalMotion {
    func clockworks(hour: Int) {
        let bob = StoryInk.drawing(CGSize(width:24,height:60)) { p in
            p.pipe(0,55,0,12,2.6)
            p.eyelet(0,12,10)
            p.oval(0,12,6,6,p.jade)
            p.oval(-2,15,3,2.4,p.cream)
        }
        let swing = stamp(root,bob,0,139,pivot:.init(x:0.5,y:55/60))
        move(swing,"transform.rotation.z") { 0.176 * sin($0 * .pi * 1.6) }
        for long in [false,true] {
            let hand = stamp(root,StoryInk.hand(long:long),0,190,pivot:.init(x:0.5,y:7/42))
            hand.name = long ? "Stillwick.Minute" : "Stillwick.Hour"
            move(hand,"transform.rotation.z",rate:1) { t in
                let hours = CGFloat(hour%12) + t/30
                return -2*CGFloat.pi * (long ? t/30 : hours/12)
            }
        }
    }
}
