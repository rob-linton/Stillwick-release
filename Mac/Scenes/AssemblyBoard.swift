import CoreGraphics

/// A cedar frame, curled indigo tiles and the paper map that stays
/// behind the posted seal. The lower recess awaits a separate sheet.
enum AssemblyBoard {
    static let size = CGSize(width: 174, height: 238)

    static func drawing() -> CGImage? {
        StoryInk.drawing(size) { pen in
            for s: CGFloat in [-1,1] {
                pen.c.saveGState()
                pen.c.scaleBy(x: s, y: 1)
                pen.upright()
                pen.c.restoreGState()
            }
            pen.shape([(-58,48),(-58,169),(58,169),(58,48)], 0x44293d)
            for y: CGFloat in [54, 75, 96, 117, 138] {
                pen.shape([(-51,y),(-51,y+20),(51,y+20),(51,y)], 0x835037)
                pen.line(-49,y+18,49,y+18,1.4,0xc57e45)
                pen.line(-44,y+6,21,y+7,0.8,0x663846)
            }
            pen.shape([(-47,111),(-46,151),(45,152),(46,111)], 0xffda85)
            pen.line(-44,149,42,149,1,pen.cream)
            pen.line(-43,113,42,113,1,0xc87745)
            for (x,y) in [(0,141),(-34,121),(27,139)] {
                let x = CGFloat(x), y = CGFloat(y)
                pen.oval(x,y,4,4,0x56703f)
                pen.oval(x-1,y+2,3.4,3.4,0x8cab54)
                pen.oval(x-2,y+4,1,1,0xffde69)
            }
            pen.line(-27,112,-10,127,6,0x459fa2)
            pen.line(-10,127,26,132,5,0x459fa2)
            pen.line(-7,126,13,129,0.9,0x98ede1)
            pen.line(26,132,37,151,6,0x459fa2)
            pen.line(-45,116,5,129,2,pen.cream)
            pen.line(5,129,43,121,2,pen.cream)
            for (x,y) in [(-27,129),(-5,118),(16,137),(31,114)] {
                let x = CGFloat(x), y = CGFloat(y)
                pen.shape([(x-5,y),(x-5,y+7),(x+5,y+7),(x+5,y)], pen.cream)
                pen.shape([(x-8,y+6),(x,y+13),(x+8,y+6)], 0xcb483c)
                pen.line(x,y+1,x,y+4,3,0x764535)
            }
            for s: CGFloat in [-1,1] {
                pen.c.saveGState()
                pen.c.scaleBy(x: s, y: 1)
                pen.sideNote()
                pen.eaves()
                pen.c.restoreGState()
            }
            pen.line(-48,48,48,48,4,pen.ink)
            pen.line(-47,50,47,50,1.4,0xc46a36)
            pen.line(0,199,0,225,5,pen.ink)
            pen.line(0,201,0,225,2.8,pen.gold)
            pen.oval(0,222,6,6,pen.ink)
            pen.oval(0,222,5,5,pen.gold)
            pen.oval(-1,224,2,2,pen.cream)
            pen.seal(nil, x: 0, y: 181, radius: 17)
        }
    }
}

private extension StoryInk {
    func upright() {
        shape([(51,4),(51,174),(64,174),(65,4)], 0x954335)
        line(54,4,54,172,2.7,0xef9b52)
        line(61,4,61,172,2.7,0x64323b)
        shape([(42,3),(44,11),(49,14),(49,25),(66,25),(66,14),(72,11),(74,3)], 0x344b61)
        line(48,11,69,11,1.4,0x9eb2bd)
        for y: CGFloat in [24,51,157] {
            line(49,y,66,y,7,ink)
            line(49,y,66,y,5,gold)
            line(51,y+1,62,y+1,1.5,cream)
        }
        shape([(39,6),(37,19),(68,19),(63,6)], 0x246474)
        line(37,19,68,19,3.7,ink)
        line(38,19,67,19,2,gold)
        for x: CGFloat in [40, 50, 62, 70] {
            let y = 33 - abs(x-52)/2
            line(53,20,x,y,3,jade)
            oval(x-3,y-5,5,3,0x72b945)
            flower(x,y,6,0xff697a)
        }
    }

    func sideNote() {
        shape([(26,66),(24,100),(45,102),(47,68)], 0xffdea1)
        for y: CGFloat in [74,78,82] { line(30,y,41,y+1,1.3,0x995139) }
        line(29,93,41,94,3,jade)
        oval(35,99,2.3,2.3,0xc3453c)
        oval(41,148,2.8,2.8,0xc3453c)
    }

    func eaves() {
        shape([(0,155),(64,155),(81,174),(54,175),(0,200)], 0x732f30)
        shape([(0,174),(59,160),(81,174),(62,173),(45,178),(0,212)], 0x123457)
        for i in 0...6 {
            let x = CGFloat(i)
            line(x*8,207-x*5.6,x*9,179-x*2.1,3,0x29709b)
            line(x*8+2,207-x*5.6,x*9+2,179-x*2.1,1.1,0x91d1d8)
        }
        line(0,208,50,176,3,gold)
        line(50,176,69,173,2.6,gold)
        line(69,173,81,178,3.8,gold)
        line(0,172,57,161,3,gold)
        line(57,161,81,174,2.8,gold)
        line(0,157,65,157,2,0xff8d48)
        for i in 1...5 { oval(CGFloat(i)*10,162,1.5,1.5,gold) }
        oval(80,178,4.5,4.5,ink)
        oval(80,178,3.3,3.3,gold)
    }
}
