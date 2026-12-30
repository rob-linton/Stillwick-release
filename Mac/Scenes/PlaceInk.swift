import CoreGraphics

/// Only changes to visible features invalidate a stamp. Record ids, diary
/// entries and the passing minutes never trigger a repaint.
struct PlaceInk: Equatable {
    let kind: PlaceKind
    let step, wear, growth: Int
    let season: VillageSeason

    init(_ site: PlaceRecord, season: VillageSeason) {
        kind = site.kind
        step = site.progress
        wear = site.wear
        growth = kind == .tree || kind == .garden ? min(3, site.age) : 0
        self.season = kind == .garden || kind == .tree ? season : .spring
    }

    var done: Bool { step == 3 }
    var wood: [Int] {
        switch wear {
        case 0: return [0x623335,0xb45b32,0xe7873c,0xffc76a]
        case 1: return [0x633431,0xa44f32,0xcf8545,0xf6b253]
        case 2: return [0x492830,0x884431,0xb67849,0xe8a86c]
        default: return [0x483236,0x73504b,0x8e6a53,0xbf9771]
        }
    }
    var bronze: [Int] {
        switch wear {
        case 0: return StoryInk.gilt
        case 1: return [0x69362d,0xbe6228,0xffbd5b,0xffed9e,0xe48332]
        case 2: return [0x365056,0x538981,0xd4923e,0xffd084,0xa86836]
        default: return [0x253b46,0x286760,0x4b9284,0x91cab0,0x93633f]
        }
    }

    private var size: CGSize {
        if step == 0 { return CGSize(width: 150, height: 82) }
        switch kind {
        case .bench: return CGSize(width: 226, height: 128)
        case .garden: return CGSize(width: 214, height: 132)
        case .clock: return CGSize(width: 108, height: 274)
        case .library: return CGSize(width: 148, height: 214)
        case .tree: return CGSize(width: 266, height: 326)
        case .pier: return CGSize(width: 226, height: 104)
        case .bakery: return CGSize(width: 152, height: 186)
        case .festival: return CGSize(width: 230, height: 264)
        }
    }

    func stamp() -> CGImage? {
        StoryInk.drawing(size) { pen in
            pen.c.translateBy(x: 0, y: 9)
            let radius = size.width * (kind == .tree ? 0.23 : 0.47)
            pen.c.saveGState()
            pen.c.setAlpha(0.26)
            pen.oval(0, 1, radius, 8, 0x2d2346)
            pen.oval(0, 2, radius*0.86, 5, 0x251c31)
            pen.c.restoreGState()
            if step == 0 { pen.trestle(self); return }
            switch kind {
            case .bench: pen.parkBench(self)
            case .garden: pen.parterre(self)
            case .clock: pen.townClock(self)
            case .library: pen.bookHouse(self)
            case .tree: pen.memorialTree(self)
            case .pier: pen.landing(self)
            case .bakery: pen.breadSign(self)
            case .festival: pen.festivalGate(self)
            }
        }
    }

    /// A single illustration for the journal. Flatten the same moving
    /// parts at the supplied village time without scheduling playback.
    @MainActor
    func still(hour: Int, minute: Int, lit: Bool) -> CGImage? {
        guard done, kind == .clock || kind == .festival, let body = stamp() else { return stamp() }
        let rig = PostalMotion()
        if kind == .clock { rig.clockworks(hour:hour) }
        else { rig.festivalStrings(art:self,lit:lit) }
        rig.join(tick:minute*NeighbourShift.duration/60,moving:false)
        return StoryInk.drawing(size) { pen in
            pen.c.draw(body,in:CGRect(x:-size.width/2,y:0,width:size.width,height:size.height))
            pen.c.translateBy(x:0,y:9)
            rig.root.render(in:pen.c)
        }
    }
}

extension StoryInk {
    func panel(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat,
               _ colors: [Int], radius: CGFloat = 2, edge: CGFloat = 1.6) {
        wash(CGPath(roundedRect: CGRect(x:x,y:y,width:w,height:h), cornerWidth:radius,
                    cornerHeight:radius, transform:nil), colors, across:h>w, edge:edge)
    }

    func board(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ art: PlaceInk) {
        panel(x,y,w,h,art.wood)
        line(x+2,y+h-1.7,x+w-3,y+h-1.7,1.1,art.wood[3])
        for i in 0..<Int(w / 17) {
            let u = x+6+CGFloat(i)*16, v = y+0.47*h+1.1*cos(u)
            line(u,v,u+9+4*cos(v),v+1,0.95,art.wood[1])
            line(u+2,v+1,u+8,v+1.4,0.6,art.wood[3])
        }
        if art.wear >= 2 {
            let a = x + 0.64*w
            line(a-7,y+0.7*h,a,y+0.5*h,1.2,ink)
            line(a,y+0.5*h,a+9,y+0.55*h,1.2,ink)
            line(a,y+0.5*h,a+3,y+1,1.2,ink)
        }
    }

    /// Curving forged rails, compound branch outlines and hanging ropes.
    func arch(_ x: CGFloat, _ y: CGFloat, _ a: CGFloat, _ b: CGFloat,
              _ u: CGFloat, _ v: CGFloat, _ width: CGFloat, _ color: Int) {
        c.setStrokeColor(DayPalette.color(color))
        c.setLineWidth(width)
        c.move(to: .init(x:x,y:y))
        c.addQuadCurve(to: .init(x:u,y:v), control: .init(x:a,y:b))
        c.strokePath()
    }

    func trestle(_ art: PlaceInk) {
        for s: CGFloat in [-1,1] {
            for i: CGFloat in [-1,1] {
                line(s*38,39,s*38+i*12,2,9,ink)
                line(s*38,39,s*38+i*12,2,6,art.wood[2])
            }
        }
        board(-49,16,98,9,art)
        for y: CGFloat in [34,43] { board(-65,y,130,9,art) }
        for x: CGFloat in [-38,38] {
            for y: CGFloat in [20,38,48] { eyelet(x,y,1.45) }
            line(x-3,34,x-3,52,3,0x75412d)
            line(x,34,x,52,2,cream)
        }
        if art.kind == .tree || art.kind == .garden {
            shape([(-12,52),(-15,64),(15,64),(12,52)],0xbe4b35)
            for x: CGFloat in [-11,0,11] { line(0,64,x,69,5,0x498138) }
        } else {
            panel(-25,53,42,10,Self.marine)
            for x: CGFloat in [-19,10] { panel(x,53,5,10,art.bronze) }
            eyelet(21,57,4)
        }
    }
}
