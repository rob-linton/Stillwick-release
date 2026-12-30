import AppKit

extension PostalMotion {
    func waterfowl(_ panel: StreetPanel, young: Bool) {
        // Only the open channel below the bridge and above the pier.
        let reach: CGFloat, unit: CGFloat, x: CGFloat, y: CGFloat
        switch panel {
        case .market: (x,y,reach,unit) = (986,746,136,0.5)
        case .west: (x,y,reach,unit) = (2390,1139,439,0.86)
        case .east: (x,y,reach,unit) = (1612,1157,769,0.9)
        }
        let top = StreetJourney.size(for:panel).height-y
        let wake = StoryInk.drawing(.init(width:114,height:18)) { p in
            for s: CGFloat in [-1,1] {
                p.arch(-54,9+s*8,14,9+s*4,36,9,1.45,0xc3fff7)
                p.arch(-25,9+s*6,14,9+s*5,29,9,1,0x67d2e3)
            }
        }
        let duckling = young ? StoryInk.duck(small:true) : nil
        for n in 0..<(young ? 3 : 1) {
            let child = n > 0, delay = CGFloat(n)
            let swimmer = group(root)
            let scale = unit * (child ? 0.56 : 1)
            swimmer.setAffineTransform(.init(scaleX:scale,y:scale))
            let ripple = stamp(swimmer,wake,-4,1)
            move(ripple,"opacity",rate:5) { 0.7+0.25*sin($0*2.9+delay) }
            let bird = stamp(swimmer,child ? duckling : StoryInk.duck(small:false),0,-4,pivot:.init(x:0.5,y:0))
            move(bird,"position.y",rate:6) { -4+1.35*sin($0*2.2+delay*1.7) }
            let spacing = unit * (child ? 16+delay*40 : 0)
            travel(swimmer) { t in
                let u = (t/30)*0.6 + PostalPath.ease(t/30)*0.4
                let wobble = sin(t*0.7-delay*1.4)
                let a = x - spacing + reach*u + unit*4*wobble
                let b = top - unit*(26*u+4*wobble+(n == 1 ? 12 : 0))
                return .init(x:a,y:b)
            }
        }
    }
}

private extension StoryInk {
    static func duck(small: Bool) -> CGImage? {
        drawing(.init(width:80,height:52)) { p in
            p.shape([(-16,9),(-34,26),(-13,22),(8,26),(12,17)],small ? p.gold : 0x263945)
            p.burnish(0,15,26,11,small ? Self.gilt : [0x744338,0xc57943,0xffdf8a,0xffe7b4])
            p.burnish(-7,18,17,7,small ? Self.gilt : [0x344451,0x7e988e,0xe6d09f])
            p.arch(-21,19,-9,11,2,17,3.2,small ? p.cream : 0x116f93)
            p.arch(-21,17,-9,9,2,15,1.5,p.cream)
            p.line(14,21,15,29,14,p.ink)
            p.line(14,21,15,29,11,p.cream)
            p.burnish(17,32,12,11,small ? Self.gilt : [0x153349,0x156255,0x63c18d])
            p.shape([(25,33),(37,29),(34,27),(24,28)],0xff9833)
            p.oval(21,34,2.8,3,p.ink)
            p.oval(20,35,1,1.2,p.cream)
            p.arch(-20,7,4,2,23,8,2.5,0xc7ffff)
        }
    }
}
