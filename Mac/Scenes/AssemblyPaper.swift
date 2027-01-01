import CoreGraphics

/// Wrist-carried documents fit the 48-unit grip used by the street cast.
enum AssemblyPaper {
    static func drawing(_ call: AssemblyCall) -> CGImage? {
        if call.fieldwork?.kind == .correction { return FieldPaper.revision(call.policy) }
        return StoryInk.drawing(CGSize(width: 48, height: 48)) { pen in
            if call.occasion == .handover { pen.register() }
            else { pen.paper(call.policy, petition: call.occasion == .petition) }
        }
    }
}

private extension StoryInk {
    func register() {
        shape([(-21,7),(-20,40),(-16,44),(18,44),(21,40),(21,6),(18,3),(-17,3)], 0x56233a)
        shape([(-19,8),(-18,40),(19,40),(19,8),(16,6),(-17,6)], cream)
        for y: CGFloat in [9, 11] { line(-13,y,16,y,0.8,0xc99053) }
        shape([(-20,11),(-19,42),(-16,45),(17,45),(20,42),(20,11)], 0xb43833)
        line(-18,42,-18,14,4.4,0x782337)
        line(-15,44,-15,13,1.4,gold)
        for y: CGFloat in [13, 43] { line(-13,y,17,y,1,gold) }
        for y: CGFloat in [16, 39] { line(-21,y,-15,y,2,gold) }
        shape([(21,31),(11,31),(9,28),(11,24),(21,24)], gold)
        oval(13,27.5,1.7,1.7,ink)
        seal(nil, x: -2, y: 28, radius: 10.5)
        shape([(-10,9),(-6,9),(-5,1),(-8,3),(-11,1)], 0x14847e)
    }

    func paper(_ policy: CouncilPolicy?, petition: Bool) {
        shape([(-18,6),(-18,43),(19,43),(19,4),(-11,4)], 0xe28d46)
        shape([(-19,7),(-19,44),(17,44),(16,6),(-13,6)], cream)
        line(-16,39,13,39,1.6,0xcc5f41)
        if petition {
            for y: CGFloat in [5, 43] {
                line(-21,y,20,y,4.6,ink)
                line(-21,y,20,y,3,gold)
                line(-17,y,16,y,3,0x973231)
            }
        }
        seal(policy, x: -1, y: 28, radius: 9.8)
        for y: CGFloat in [9, 12, 15] {
            line(-14,y,y == 12 ? -2 : 4,y,1.2,0x946450)
        }
        flower(10,12,4.5,0xd1382e)
        oval(10,13,1.4,1.4,cream)
    }
}

extension StoryInk {
    /// The brass counter on the map and seal on the petition use the
    /// same insignia. A sprig of ginkgo marks an election.
    func seal(_ policy: CouncilPolicy?, x: CGFloat, y: CGFloat, radius: CGFloat) {
        c.saveGState()
        defer { c.restoreGState() }
        c.translateBy(x: x, y: y)
        c.scaleBy(x: radius/12, y: radius/12)
        oval(0,0,12,12,ink)
        oval(0,0,11,11,gold)
        oval(0,0,9.5,9.5,0x145569)
        switch policy {
        case .maintenance:
            line(-4,-6,3,4,2.8,cream)
            line(-2,6,6,1,4,gold)
        case .emergency:
            line(0,-6,0,6,4,cream)
            line(-6,0,6,0,4,cream)
        case .rotation:
            for s: CGFloat in [-1,1] {
                line(-5*s,3*s,5*s,3*s,2.2,cream)
                line(2*s,6*s,5*s,3*s,2.2,gold)
            }
        case .fairness:
            line(0,-5,0,6,2.1,gold)
            line(-6,3,6,3,1.8,cream)
            for s: CGFloat in [-5,5] {
                line(s,3,s,-2,1.5,gold)
                line(s-2,-2,s+2,-2,2.4,cream)
            }
        case .reserve:
            for y: CGFloat in [-4,0,4] { line(-4,y,4,y,3,gold) }
        case .thrift:
            oval(0,0,6,6,gold)
            oval(0,0,2,2,ink)
        case .winter:
            for _ in 0..<3 {
                line(0,-7,0,7,2,cream)
                c.rotate(by: .pi/3)
            }
        case .festival:
            oval(0,0,5.5,6.5,0xec5933)
            for y: CGFloat in [-4,0,4] { line(-4,y,4,y,1.7,cream) }
        case .teaching:
            for s: CGFloat in [-1,1] {
                line(0,-4,s*5,-2,2.8,cream)
                line(s*5,-2,s*5,5,2.8,cream)
                line(0,2,s*5,4,2.8,gold)
            }
        case nil:
            line(0,-6,0,4,1.7,gold)
            for s: CGFloat in [-1,1] {
                line(0,-2,s*5,1,2.8,gold)
                oval(s*5,1,2.5,2,cream)
            }
            oval(0,5,2.3,3,cream)
        }
    }
}
