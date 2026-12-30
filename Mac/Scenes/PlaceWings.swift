import AppKit

extension PostalMotion {
    func perching() {
        let bird = group(root)
        bird.setAffineTransform(.init(scaleX:0.60,y:0.60))
        let plumage = StoryInk.drawing(.init(width:66,height:47)) { p in
            for x: CGFloat in [-4,6] {
                p.line(x,1,x+1,12,2,p.ink)
                p.line(x,1,x+4,1,1.6,p.ink)
            }
            p.shape([(-13,16),(-31,25),(-22,24),(-31,28),(-7,21)],0x263b54)
            p.burnish(0,20,16,12,[0xf8dba2,0xff6c2e,0xb0352e])
            p.burnish(8,32,11,11,[0xe6602e,0xa33826,0x572d2a,0xb98243])
            p.shape([(17,34),(28,31),(17,29)],p.gold)
            p.oval(11,34,3.3,3.3,p.ink)
            p.oval(10,35,1,1,p.cream)
            p.burnish(-8,21,12,7,StoryInk.marine)
            p.line(-17,19,-6,20,2.3,p.cream)
        }
        let child = stamp(bird,plumage,0,0,pivot:.init(x:0.5,y:0))
        move(child,"transform.rotation.z",rate:6) { t in
            -0.35*max(0,cos(1.31*t))*max(0,cos(2.62*t))
        }
        travel(bird) { t in
            let u = PostalPath.ease((t-7)/1.2), v = PostalPath.ease((t-17)/1.2)
            let hop = sin(.pi*u)+sin(.pi*v)
            return .init(x:-86+24*u-17*v,y:106+19*hop)
        }
    }

    func flitting(dragon: Bool) {
        for i in 0..<(dragon ? 1 : 2) {
            let flight = group(root)
            let wing = StoryInk.drawing(.init(width:22,height:32)) { p in
                p.c.translateBy(x:11,y:0)
                if dragon {
                    p.burnish(-4,23,3,8,StoryInk.crystal)
                    p.burnish(-7,10,4,7,StoryInk.crystal)
                } else {
                    p.burnish(-9,19,9,12,i == 0 ? StoryInk.gilt : StoryInk.crystal)
                    p.burnish(-7,9,7,7,i == 0 ? StoryInk.scarlet : StoryInk.marine)
                    p.oval(-12,24,3,3,p.cream)
                    p.oval(-14,15,2,2,p.ink)
                }
            }
            let body = StoryInk.drawing(.init(width:8,height:42)) { p in
                p.line(0,dragon ? 2 : 13,0,29,4,p.ink)
                p.oval(0,30,3,3,dragon ? p.jade : p.ink)
            }
            stamp(flight,body,0,0)
            for s: CGFloat in [-1,1] {
                let mirror = group(flight)
                mirror.setAffineTransform(.init(scaleX:s,y:1))
                let feather = stamp(mirror,wing,0,0,pivot:.init(x:1,y:0.5))
                move(feather,"transform.scale.x",rate:12) { t in
                    0.61 + 0.39*cos(t*(dragon ? 28 : 19)+CGFloat(i))
                }
            }
            travel(flight) { t in
                let a = t+CGFloat(i)*4.4
                let hover = (dragon ? 107 : 68)*sin(0.68*a)+26*sin(a*0.81)
                let breeze = 20*cos(a*1.4)+11*sin(a*2.2)
                return CGPoint(x:hover,y:(dragon ? 101 : 129)+breeze)
            }
        }
    }

    func drifting(_ visit: PlaceVisitor) {
        let lights = visit == .fireflies
        let dot = lights ? DayInk.insect.image() : StoryInk.drawing(.init(width:16,height:16)) { p in
            let autumn = visit == .drift(.autumn)
            p.burnish(0,8,5,7,autumn ? StoryInk.scarlet : [0xe25877,0xffb2c5,0xffede5])
            p.line(0,2,0,9,1.2,p.cream)
        }
        for n in 0..<7 {
            let fly = stamp(root,dot,0,0)
            let seed = CGFloat(n)
            move(fly,"opacity",rate:4) { t in
                if lights { return max(0,0.48+0.5*sin(t*2.1+seed)) }
                return max(0,1-abs(t-(seed*3+6))/5)
            }
            if !lights { move(fly,"transform.rotation.z",rate:3) { $0*2+seed } }
            travel(fly) { t in
                let a = t + seed*4
                let x = 75*sin(seed*2.3)+32*cos(a)
                let height = lights ? 130+48*cos(a*0.6) : 140-15*(t-seed*3-6)
                return .init(x:x,y:height+8*sin(1.7*a))
            }
        }
    }
}
