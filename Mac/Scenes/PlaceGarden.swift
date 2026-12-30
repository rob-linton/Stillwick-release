import CoreGraphics

/// Indexed by season. Within each cluster the darkest leaves face the
/// street and warm specks of sunlight pick out the upper-left silhouette.
private extension PlaceInk {
    var foliage: [Int] {
        switch season {
        case .spring: return [0x52244b,0xa43d68,0xf47091,0xffb1c2,0xffeedb]
        case .summer: return [0x124550,0x147051,0x54a236,0x9bcf32,0xe0ed52]
        case .autumn: return [0x7a2a35,0xb42d25,0xe55719,0xff9621,0xffdc55]
        case .winter: return [0x405867,0x708599,0xaddbea,0xe3f6ff,0xffffed]
        }
    }
}

extension StoryInk {
    func parterre(_ art: PlaceInk) {
        for x: CGFloat in [-74,74] {
            panel(x-9,1,18,46,art.wood)
            panel(x-12,1,24,9,Self.marine)
        }
        board(-86,30,172,15,art)
        if art.step == 1 { return }
        burnish(0,44,89,9,[0x3c2a2e,0x74432e])
        if art.done {
            for n in -8...8 {
                let x = CGFloat(n)*9
                spray(x,40,lean:sin(x)*9,height:18+5*sin(x),size:1.22)
            }
            for n in -9...9 {
                let x = CGFloat(n)*9.6
                let a = CGFloat(n)*2.97
                let length = CGFloat(19+art.growth*8-art.wear*3)+11*cos(x)
                let lean = 8*sin(a*0.64)
                let y = 43 + (art.season == .winter ? length*0.46 : length)
                arch(x,40,x+lean*1.4,y-17,x+lean,y,3,0x225448)
                spray(x,41,lean:lean,height:y-43,size:0.74)
                if art.season == .winter {
                    oval(x+lean,y,7,3,0xe8fbff)
                } else if n.isMultiple(of:2) || art.growth >= 2 {
                    let tones = art.season == .summer ? [0x9965d4,0x7baaff,cream] : Array(art.foliage.suffix(3))
                    flower(x+lean,y,8+sin(x)*3,tones[(n+9)%tones.count])
                    flower(x+lean-5,y+3,4,cream)
                    flower(x+lean+4,y-6,4,tones[(n+11)%tones.count])
                }
            }
        }
        for i in 0..<13 {
            let x = CGFloat(i)*13.2-86
            panel(x,11,13.2,34,art.wood)
            eyelet(x+6.6,39,1.5)
        }
        board(-92,6,184,8,art)
        board(-94,42,188,8,art)
        for x: CGFloat in [-79,79] { panel(x-5,8,10,38,Self.marine) }
        if art.done {
            panel(-23,14,46,27,Self.marine,radius:10)
            flower(0,28,9,cream)
            for x: CGFloat in [-14,14] { eyelet(x,28,2) }
            for x: CGFloat in [-84,-65,-37,36,47,76] {
                let v = 32 + 12*sin(x)
                spray(x,52,lean:9*sin(x),height:v-52,size:0.7)
                flower(x+8*sin(x),v,4,art.season == .summer ? 0x98a7ff : 0xffb8c1)
            }
        }
    }

    private func spray(_ x: CGFloat, _ y: CGFloat, lean: CGFloat, height: CGFloat, size: CGFloat) {
        arch(x,y,x+lean*1.6,y+height*0.3,x+lean,y+height,2,0x1d5346)
        for n in 1...6 {
            let t = CGFloat(n)/6
            let u = x+lean*t*(3.2-2.2*t), v = y+t*height
            let s: CGFloat = n%2 == 0 ? 1 : -1
            let end = u+s*size*(8+3*sin(u)), high = v + size*(4+6*cos(u))
            let tone = n%3 == 0 ? 0xa4ca3a : n%3 == 1 ? 0x639832 : 0x228045
            shape([(u,v),((u+end)/2,v+5*size),(end,high),((u+end)/2,high-5*size)],tone)
            line(u,v,end,high,0.83,0xdde965)
        }
    }

    func memorialTree(_ art: PlaceInk) {
        // The plaque stays within reach while the tree grows.
        burnish(0,9,54,11,[0x59404a,0x9d7962,0xffdd9c])
        burnish(0,13,47,8,[0x392c39,0x5b3f2a])
        for side: CGFloat in [-1,1] {
            panel(32*side-3,9,6,62,art.wood)
            pipe(side*32,38,0,56,2)
        }
        if art.step > 1 {
            c.saveGState()
            c.translateBy(x:0,y:12)
            let scale = art.done ? 0.69 + CGFloat(art.growth)*0.1 : 0.49
            c.scaleBy(x:scale,y:scale)
            for i: CGFloat in [-2,-1,0,1,2] {
                let x = i*43, y = 245-i*i*17-i*11
                for width: CGFloat in [21,16,6] {
                    let tone = width == 21 ? ink : width == 16 ? 0x754134 : 0xba6b3b
                    let u: CGFloat = width == 6 ? -5 : 0
                    arch(-6+u,99,x*0.65+u,116-i*20,x,y,width*0.57,tone)
                    arch(u,0,-17+u,81,12+u,164,width,tone)
                    arch(0,36,0,9,x*0.38,0,width*0.42,tone)
                }
                arch(x*0.78,y-43,x,y-14,x+18,y+10,3,0x623636)
            }
            arch(-5,11,-19,78,-1,131,2,0xffc671)
            arch(4,18,-6,61,2,113,2.3,0x542635)
            arch(0,66,-5,77,-1,96,2,0xf09c58)
            for x: CGFloat in [-34,-21,15,27] {
                spray(x,1,lean:5*sin(x),height:20+8*cos(x),size:1.1)
            }
            if art.done {
                for (n,x) in [0,-27,37,-78,74,-43,4,52].enumerated() {
                    let y: CGFloat = [246,211,216,175,152,153,178,125][n]
                    let r: CGFloat = [44,49,47,41,42,38,34,39][n]
                    crown(CGFloat(x),y,r,art:art)
                }
            } else {
                for i: CGFloat in [-2,-1,0,1,2] { crown(i*43,245-i*i*17-i*11,22,art:art) }
            }
            c.restoreGState()
        }
        panel(-25,18,50,42,Self.marine,radius:10)
        panel(-21,22,42,34,art.bronze,radius:8)
        if art.done {
            flower(0,43,9,0xb52d42)
            for y: CGFloat in [28,31] { line(-9,y,9,y,1.3,ink) }
        }
    }

    private func crown(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat, art: PlaceInk) {
        let colors = art.foliage
        let snow = art.season == .winter
        let half = radius * (snow ? 0.28 : 0.74)
        oval(x,y,radius*0.8,half*0.85,colors[0])
        // Separate lobes, branches visible between them. Flower and
        // highlight placement is a function of position, never RNG.
        for n in 0..<26 {
            let a = CGFloat(n)*2.4+x
            let u = x+radius*(0.56+0.31*sin(a*7))*cos(a)
            let v = y+half*(0.53+0.4*sin(a*3))*sin(a)
            let size = radius*(0.29+0.045*sin(a*9))
            let h = snow ? size*0.42 : size*0.8
            let shade = v < y-5 ? 0 : v < y+7 ? 1 : 2
            oval(u,v,size,h,colors[shade])
            for i in 0..<15 {
                let b = CGFloat(i)*2.4+v
                let m = u+size*cos(b)*0.91, z = v+h*sin(b)
                let light = max(0,min(4,shade+1+Int((sin(b)-cos(b)*0.4)*1.4)))
                oval(m,z,3.3+sin(v),2.4,colors[light])
                oval(m-1,z+1,1.6,1.4,colors[min(4,light+1)])
            }
            if n%2 == 0 && art.season == .spring {
                flower(u-2,v,3+sin(a),0xffd7e2)
            }
        }
    }
}
