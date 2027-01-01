import CoreGraphics

/// Lacquered surveyor's transit. The barrel rotates behind its brass
/// bearing and each observer sets the tilt from their side of the table.
enum FieldTransit {
    static func angle(_ t: Int) -> CGFloat {
        let demand = EncounterInstrument.pressure(t)
        return 0.49 * demand
    }

    static func base() -> CGImage? {
        StoryInk.drawing(CGSize(width: 80, height: 65)) { p in
            for x: CGFloat in [-28,28,0] {
                p.line(x,5,0,44,7,p.ink)
                p.line(x,5,0,44,4.5,x == 0 ? 0xb63b28 : 0x7e3032)
                p.line(x-1,5,-1,43,1.6,0xfe8b47)
                p.line(x-4,4,x+4,4,5,p.ink)
                p.line(x-3,5,x+3,5,2,p.gold)
            }
            p.line(-14,34,14,34,8,p.ink)
            p.line(-14,35,14,35,4,p.gold)
            for x: CGFloat in [-10,0,10] {
                p.oval(x,34,2,2,p.ink)
                p.oval(x,35,1.4,1.2,p.cream)
            }
            p.oval(0,49,15,15,p.ink)
            p.oval(0,49,13,13,p.gold)
        }
    }

    static func tube() -> CGImage? {
        StoryInk.drawing(CGSize(width: 94, height: 32)) { p in
            p.shape([(-42,11),(-42,21),(5,24),(5,8)],0x9c5835)
            p.line(-39,19,2,20,2,p.gold)
            p.shape([(-26,9),(-26,23),(38,28),(38,4)],0x193d57)
            p.line(-23,19,35,22,6,0x297e8a)
            p.line(-23,21,35,24,1.8,0x78e0da)
            for x: CGFloat in [-42,-26,19,35] {
                let r: CGFloat = x == -42 ? 6 : x == -26 ? 8 : 12
                p.line(x,16-r,x,16+r,6,p.ink)
                p.line(x,16-r,x,16+r,4,p.gold)
                p.line(x-1,15,x-1,14+r,1.7,p.cream)
            }
            p.oval(40,16,5,13,p.ink)
            p.oval(40,16,3.7,11,0x368cba)
            p.oval(40,20,2.4,5,0xc5ffff)
            p.oval(41,10,1.7,2,0x82dedd)
        }
    }

    static func bearing() -> CGImage? {
        StoryInk.drawing(CGSize(width: 26, height: 26)) { p in
            p.oval(0,13,12,12,p.ink)
            p.oval(0,13,10.5,10.5,p.gold)
            p.oval(0,13,8,8,p.cream)
            p.shape([(-6,9),(-2,16),(6,19),(2,11)],0xe44c28)
            p.oval(0,13,2,2,p.ink)
        }
    }
}
