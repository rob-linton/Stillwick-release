import CoreGraphics

enum FieldPaper {
    /// Keep the earlier agenda visible until the returning hand pins
    /// the revision. Vermilion ribbons mark a proposal awaiting debate.
    static func oldAgenda(_ policy: CouncilPolicy?) -> CGImage? {
        StoryInk.drawing(CGSize(width: 48, height: 48)) { p in
            p.shape([(-20,7),(-20,44),(18,42),(21,4)],0xe1b56d)
            p.seal(policy, x: -2, y: 29, radius: 9)
            for y: CGFloat in [11,15] { p.line(-14,y,13,y,1.4,0x935635) }
            p.line(-16,12,14,38,2.5,0xad3e2b)
            p.oval(0,41,2.2,2.2,p.ink)
        }
    }

    static func revision(_ policy: CouncilPolicy?) -> CGImage? {
        StoryInk.drawing(CGSize(width: 48, height: 48)) { p in
            p.shape([(-22,5),(-22,45),(22,45),(22,5)],0x153f63)
            p.shape([(-17,7),(-17,43),(17,43),(17,7)],p.cream)
            p.line(-14,39,14,39,1.6,p.jade)
            p.seal(policy, x: -2, y: 27, radius: 10)
            for y: CGFloat in [11,14] { p.line(-13,y,-2,y,1.4,0x835c3c) }
            p.shape([(4,15),(12,15),(15,1),(9,5),(5,1)],0xd3372d)
            p.flower(8,15,5,0xef6332)
            p.oval(8,15,2.2,2.2,p.gold)
            p.oval(0,41,1.8,1.8,0xb8332e)
        }
    }

    /// A pupil receives a woodcut of the observation instrument and
    /// its subject, using the same scroll rollers as a council lesson.
    static func lesson(_ subject: InquirySubject) -> CGImage? {
        EncounterFolio.rollers(history: true) { p in
            p.shape([(-34,5),(-34,47),(34,47),(34,5)],0x1c3663)
            p.shape([(-34,9),(-34,43),(34,43),(34,9)],0x307789)
            p.oval(-18,32,4,4,p.cream)
            p.oval(-16,34,3.5,3.5,0x307789)
            for (x,y): (CGFloat,CGFloat) in [(-26,22),(1,36),(26,33),(-25,37),(11,27)] {
                p.line(x-2,y,x+2,y,1.4,p.cream)
                p.line(x,y-2,x,y+2,1.4,p.cream)
            }
            p.shape([(-34,19),(-21,14),(-2,19),(12,14),(34,22),(34,9),(-34,9)],0x1a455f)
            for x: CGFloat in [-16,1] {
                p.line(x,10,-8,26,4,p.ink)
                p.line(x,10,-8,26,2,p.gold)
            }
            p.line(-20,20,9,34,8,p.ink)
            p.line(-20,20,9,34,5,p.gold)
            p.line(-18,22,9,35,1.4,p.cream)
            p.line(6,38,11,29,5,p.ink)
            p.line(7,38,11,30,3,0x84d7e7)
            p.oval(-8,25,3,3,p.ink)
            p.oval(-8,25,1.5,1.5,p.gold)
            p.seal(subject.remedy, x: 18, y: 19, radius: 10)
            for y: CGFloat in [8,44] { p.line(-33,y,33,y,1.8,p.gold) }
        }
    }
}
