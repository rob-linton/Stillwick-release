import CoreGraphics

/// A brass balance on the council table. Each speaker briefly touches
/// their own pan. The other pan stays plumb while the crossbar moves.
enum EncounterBalance {
    static let base = CGSize(width: 58, height: 73)
    static let beam = CGSize(width: 86, height: 22)
    static let tray = CGSize(width: 30, height: 47)
    static let span: CGFloat = 32
    static let pivot: CGFloat = 61

    static func column() -> CGImage? {
        StoryInk.drawing(base) { p in
            p.oval(0,5,23,4,p.ink)
            p.oval(0,7,22,3,p.gold)
            p.shape([(-16,8),(-4,24),(-4,57),(4,57),(4,24),(16,8)],0xa55630)
            p.line(-2,17,-2,53,2.4,p.gold)
            p.shape([(-8,13),(-4,15),(0,25),(4,15),(8,13),(0,11)],p.jade)
            for y: CGFloat in [10,26,32,48] {
                p.line(-6,y,6,y,4.4,p.ink)
                p.line(-6,y+1,6,y+1,2.6,p.gold)
                p.line(-4,y+1,0,y+1,1.2,p.cream)
            }
            // Enamel dial behind the needle.
            p.oval(0,54,15,13,p.ink)
            p.oval(0,55,14,12,p.gold)
            p.oval(0,55,12,10,0x256074)
            for x: CGFloat in [-8,-4,0,4,8] {
                p.line(x,47+abs(x)/3,x*0.8,50+abs(x)/3,1.5,p.cream)
            }
        }
    }

    static func crossbar() -> CGImage? {
        StoryInk.drawing(beam) { p in
            for side: CGFloat in [-1,1] {
                p.shape([(0,13),(22*side,11),(36*side,16),(32*side,9),(0,8)],0xcb6c31)
                p.line(0,14,24*side,12,2.5,p.gold)
                p.line(24*side,12,36*side,17,2.5,p.gold)
                p.line(26*side,13,32*side,16,1.2,p.cream)
                p.oval(side*span,11,4,4,p.ink)
                p.oval(side*span,11,2.4,2.4,p.gold)
                p.oval(side*span,11,1,1,p.ink)
            }
            p.line(0,10,0,1,2.8,0xff563c)
            p.oval(0,11,8,8,p.ink)
            p.oval(0,11,6.6,6.6,p.gold)
            p.oval(0,11,4.5,4.5,0xab3025)
            p.oval(-1,13,2.8,1.5,p.cream)
        }
    }

    static func pan(left: Bool) -> CGImage? {
        StoryInk.drawing(tray) { p in
            for x: CGFloat in [-11,11] {
                p.line(x,11,0,46,2.6,p.ink)
                p.line(x,11,0,46,1.3,p.gold)
                for i: CGFloat in [1,2,3] { p.oval(x*i/4,46-35*i/4,1.5,1.5,p.gold) }
            }
            p.oval(0,11,14,3,p.ink)
            p.oval(0,12,14,2.5,0xc06f30)
            p.oval(0,14,6.5,5.4,p.ink)
            p.oval(0,15,5.5,4.9,left ? 0x138791 : 0xdd4931)
            p.oval(-2,17,2.4,1.6,p.cream)
            p.shape([(-14,11),(14,11),(9,5),(0,3),(-9,5)],0xad4926)
            p.line(-12,10,12,10,2.8,p.gold)
            p.line(-9,10,-3,10,1.5,p.cream)
            p.line(-4,3,4,3,2.3,p.gold)
        }
    }
}
