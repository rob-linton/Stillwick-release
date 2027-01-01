import CoreGraphics

/// Fold-out city records on an indigo lectern. The upper leaf turns
/// on its binding to uncover a second woodcut. The date ribbons hang
/// below the pages so the hinges never cover them.
enum FieldAtlas {
    static func angle(_ t: Int) -> CGFloat {
        .pi * FieldInstruments.ease(t - 804, over: 150)
    }

    static func openBook(_ policy: CouncilPolicy?) -> CGImage? {
        StoryInk.drawing(CGSize(width: 90, height: 70)) { p in
            p.shape([(-43,8),(-42,63),(-10,66),(0,63),(10,66),(42,63),(43,8),(0,5)],0x193358)
            for s: CGFloat in [-1,1] {
                p.shape([(0,9),(s*37,13),(s*37,62),(s*6,65),(0,62)],0xd28438)
                p.shape([(0,11),(s*37,16),(s*37,63),(s*8,66),(0,63)],p.cream)
                for x: CGFloat in [10,20] {
                    p.shape([(s*x,18),(s*x,2),(s*(x+3),5),(s*(x+6),2),(s*(x+6),18)],x == 10 ? 0xdb4431 : p.jade)
                }
                p.line(s*3,59,s*33,58,1.6,0xc75135)
                p.line(s*5,20,s*32,23,1.2,0xa65b3c)
            }
            p.seal(policy, x: -19, y: 43, radius: 12.5)
            for y: CGFloat in [25,28] { p.line(-31,y,-10,y,1.4,0x86534c) }
            p.shape([(4,24),(5,54),(33,54),(33,26)],0x87d9d4)
            p.oval(25,47,5,5,0xe85137)
            p.shape([(5,37),(11,45),(18,39),(26,41),(33,34),(33,26),(5,24)],0x29777a)
            for x: CGFloat in [11,22] {
                p.shape([(x-4,27),(x+4,27),(x+4,33),(x-4,33)],p.cream)
                p.shape([(x-6,33),(x,39),(x+6,33)],0x274666)
                p.line(x,27,x,31,2,0x904634)
            }
        }
    }

    static func leaf(_ subject: InquirySubject) -> CGImage? {
        StoryInk.drawing(CGSize(width: 38, height: 58)) { p in
            p.shape([(-18,2),(-18,53),(-10,57),(17,55),(17,6)],0xffdf9b)
            p.line(-15,50,14,48,2,0xc94827)
            p.seal(subject.remedy, x: 0, y: 34, radius: 11)
            for y: CGFloat in [9,13,17] { p.line(-13,y,y == 9 ? 0 : 11,y+1,1.4,0x8c5342) }
            p.shape([(9,6),(16,15),(17,6)],0xfffce7)
            p.line(-17,5,-17,51,1.3,0xc7773b)
        }
    }
}
