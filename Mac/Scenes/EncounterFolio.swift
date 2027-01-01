import CoreGraphics

/// One small strip for the current meeting. The closed ends share the
/// same cell so carrying, unfolding and folding all use one wrist anchor.
enum EncounterFolio {
    static let size = CGSize(width: 76, height: 52)
    private static let count = 13

    static func cell(at offset: Int) -> CGRect {
        let t = max(0, min(1, CGFloat(min(offset - 798, 985 - offset)) / 44))
        let frame = (CGFloat(count - 1) * t*t*(3 - 2*t)).rounded()
        return CGRect(x: frame / CGFloat(count), y: 0, width: 1 / CGFloat(count), height: 1)
    }

    static func sheet(_ call: AssemblyCall, detail: AssemblyEncounter) -> CGImage? {
        let history = detail.kind == .lesson
        return rollers(history: history) { pen in
            if history { pen.history(call.policy) }
            else { pen.drafts(call.policy, detail) }
        }
    }

    static func rollers(history: Bool, paint: (StoryInk) -> Void) -> CGImage? {
        let width = size.width * CGFloat(count)
        return StoryInk.drawing(CGSize(width: width, height: size.height)) { pen in
            for i in 0..<count {
                let edge = 7 + CGFloat(i)*2.15
                pen.c.saveGState()
                pen.c.translateBy(x: size.width * (CGFloat(i) + 0.5) - width/2, y: 0)
                pen.c.saveGState()
                pen.c.clip(to: CGRect(x: -edge, y: 3, width: edge*2, height: 46))
                paint(pen)
                pen.c.restoreGState()
                for x in [-edge,edge] {
                    pen.line(x,5,x,47,6.4,pen.ink)
                    pen.line(x,5,x,47,4.3,history ? 0x1c3871 : 0xa4323b)
                    pen.line(x-1,9,x-1,41,1.3,history ? 0x5887d0 : 0xf97345)
                    for y: CGFloat in [5,45] {
                        pen.line(x,y,x,y+2,4.4,pen.gold)
                        pen.oval(x-0.5,y+1,1.3,0.8,pen.cream)
                    }
                }
                pen.c.restoreGState()
            }
        }
    }
}

private extension StoryInk {
    /// A silk hinge joins the existing rule and a proposed qualification.
    /// A ribbon clasp marks an accepted revision, a cord marks a refusal.
    func drafts(_ policy: CouncilPolicy?, _ detail: AssemblyEncounter) {
        shape([(-34,6),(-34,47),(-1,45),(33,47),(34,6),(0,4)],0x9e253c)
        shape([(-33,10),(-33,47),(0,44),(0,7)],cream)
        shape([(0,7),(0,44),(33,47),(33,10)],0xf8db94)
        line(0,7,0,44,2.1,0x9e4542)
        for x: CGFloat in [-16,16] {
            line(x-12,41,x+12,41,2.2,x < 0 ? jade : 0xc23730)
            for y: CGFloat in [12,15] { line(x-10,y,x+(y == 12 ? 1 : 10),y,1.2,0x9d634c) }
        }
        seal(policy, x: -16, y: 28, radius: 10)
        switch detail.condition {
        case .winter: seal(.winter, x: 16, y: 28, radius: 10)
        case .emergency: seal(.emergency, x: 16, y: 28, radius: 10)
        case .meals:
            oval(16,29,7,6,cream)
            shape([(7,30),(25,30),(22,23),(19,21),(13,21),(10,23)],0xba382f)
            line(11,27,21,27,1.8,gold)
            line(13,20,19,20,2,ink)
        case .earlyReview:
            oval(16,28,10,10,ink)
            oval(16,28,8.5,8.5,gold)
            oval(16,28,7,7,cream)
            line(16,33,16,28,2.2,ink)
            line(16,28,21,26,2.2,ink)
        case nil: break
        }
        if detail.choice == .acceptTerms {
            shape([(-4,15),(4,15),(5,3),(0,6),(-4,3)],jade)
            flower(0,14,5.8,0xd44c31)
        } else if detail.choice == .refuseTerms {
            line(-5,12,5,12,3.2,ink)
            line(-4,12,4,12,1.2,gold)
        }
    }

    /// The village history is a three-panel woodcut. The old roof stays
    /// in frame while the river and cherry trees come into view.
    func history(_ policy: CouncilPolicy?) {
        shape([(-35,5),(-35,47),(35,47),(35,5)],0x193267)
        shape([(-33,10),(-33,44),(33,44),(33,10)],0x77cce1)
        oval(16,34,8,8,0xffba4c)
        shape([(-35,24),(-22,38),(-12,29),(0,42),(13,28),(27,35),(35,30),(35,10),(-35,10)],0x367e84)
        shape([(-35,12),(-9,20),(13,20),(35,16),(35,10),(-35,10)],0xe0f2da)
        line(-25,12,19,12,1.2,0x4aabd1)
        for y: CGFloat in [17,24,31] {
            shape([(-8,y),(-8,y+5),(8,y+5),(8,y)],cream)
            for x: CGFloat in [-6,0,6] { line(x,y,x,y+4,1.6,0xa73b23) }
            shape([(-11,y+4),(0,y+10),(11,y+4)],0x214067)
            line(-9,y+4,9,y+4,1,gold)
        }
        line(0,40,0,44,1.6,gold)
        for x: CGFloat in [-24,23] {
            line(x,17,x,28,2.2,0x85413e)
            flower(x,29,7.8,0xff889d)
            flower(x-4,25,5.3,0xf55b81)
        }
        for x: CGFloat in [-11,11] { line(x,8,x,43,1.6,gold) }
        for y: CGFloat in [8,44] { line(-33,y,33,y,1.5,gold) }
        seal(policy, x: 23, y: 15, radius: 7.5)
    }
}
