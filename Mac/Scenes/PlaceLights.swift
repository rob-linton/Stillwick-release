import AppKit

extension StoryInk {
    func festivalGate(_ art: PlaceInk) {
        for s: CGFloat in [-1,1] {
            let x = 85*s
            panel(x-6,0,12,219,art.wood)
            panel(x-14,1,28,27,Self.marine)
            for y: CGFloat in [26,40,193,217] { panel(x-10,y,20,6,art.bronze) }
            eyelet(x,228,7)
            if art.step > 1 {
                pipe(x,176,s*62,210,3.4)
                panel(x-9,44,18,34,Self.scarlet)
                flower(x,62,7,cream)
            }
        }
        board(-100,204,200,12,art)
        // The plaque marks the knot where the festival ribbons are tied.
        arch(-85,194,0,160,85,194,4.3,ink)
        arch(-85,194,0,160,85,194,2,gold)
        line(0,210,0,100,3,ink)
        line(0,206,0,99,1.4,gold)
        panel(-13,97,26,31,art.wood)
        if art.step == 1 { return }
        flower(0,113,10,cream)
        for s: CGFloat in [-1,1] {
            arch(0,231,s*73,208,s*108,232,16,ink)
            arch(0,231,s*73,208,s*108,232,12,0x185166)
            arch(0,235,s*73,212,s*108,236,2,0x85dacf)
            arch(0,226,s*73,203,s*108,227,2.3,gold)
            eyelet(108*s,232,5)
            for i in 1...4 {
                let x = CGFloat(i)*s*19, y = 177+x*x/425
                shape([(x-7,y),(x+7,y),(x,y-17)], i%2 == 0 ? 0xffb246 : 0xcc2737)
                line(x-4,y-5,x+4,y-5,1.5,cream)
            }
        }
        guard art.done else { return }
        eyelet(0,232,13)
        flower(0,232,9,0xe3413a)
    }

    static func paperLight(_ red: Bool, lit: Bool) -> CGImage? {
        drawing(CGSize(width:38,height:68)) { p in
            p.line(0,5,0,67,1.8,p.ink)
            p.line(0,3,0,12,4,red ? 0xbb2b36 : p.jade)
            p.burnish(0,35,16,21,red ? Self.scarlet : Self.gilt)
            p.oval(-1,35,11,19,lit ? p.cream : red ? 0xff772b : 0xffdc84)
            for y: CGFloat in [-15,-10,-5,0,5,10,15] {
                let w = 15.5 - y*y/42
                p.arch(-w,35+y,0,31+y,w,35+y,1.2,red ? 0xb13623 : 0xb97522)
            }
            for y: CGFloat in [13,53] { p.panel(-8,y,16,5,Self.marine) }
            p.flower(0,35,6,lit ? p.cream : 0xffd387)
        }
    }
}

extension PostalMotion {
    func festivalStrings(art: PlaceInk, lit: Bool) {
        let red = StoryInk.paperLight(true,lit:lit), yellow = StoryInk.paperLight(false,lit:lit)
        let aura = lit ? StoryInk.firelight() : nil
        for i in -2...2 where art.wear < 3 || i != 1 {
            let x = CGFloat(i)*34, y = 177+x*x/425
            let anchor = group(root,x,y)
            stamp(anchor,i%2 == 0 ? red : yellow,0,-34)
            move(anchor,"transform.rotation.z",rate:5) { t in
                0.075*sin(t*1.85+x/54) + 0.045*cos(t*0.8-x/69)
            }
            if let aura {
                let shine = stamp(anchor,aura,0,-33,size:.init(width:92,height:92))
                move(shine,"opacity",rate:4) { 0.68+0.17*sin($0*2.5+x) }
            }
        }
    }
}

extension PostalMotion {
    func afterglow() {
        let fire = StoryInk.firelight()
        let paper = DayInk.paper.image()
        for i in -2...2 {
            let x = CGFloat(i)*34, y = 144+x*x/425
            let glow = group(root,x,y)
            stamp(glow,fire,0,0,size:.init(width:91,height:91))
            stamp(glow,paper,0,0,size:.init(width:24,height:34))
            move(glow,"opacity",rate:3) { t in 0.79+0.11*cos(t*2.75+x) }
        }
    }
}
