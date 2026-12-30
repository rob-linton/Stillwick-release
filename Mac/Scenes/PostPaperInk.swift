import Foundation
import CoreGraphics

/// Draw once per stop. The figure owns its sleeve, fingers, pen and
/// paper, so the tabletop and slot can sit just behind that drawing.
extension StoryInk {
    func letter(_ x: CGFloat, _ y: CGFloat, seal: Int = 0xe7383e) {
        shape([(x-13,y-8),(x-13,y+8),(x+13,y+8),(x+13,y-8)],cream)
        line(x-12,y-7,x,y+2,1,0xb06e45)
        line(x+12,y-7,x,y+2,1,0xb06e45)
        shape([(x-13,y+8),(x+13,y+8),(x,y-2)],0xfffef5)
        oval(x,y-2,3.5,3.5,ink)
        oval(x,y-1.6,2.8,2.8,seal)
        oval(x-0.6,y-1,1,1,cream)
    }

    func letterBox() {
        shape([(47,2),(50,8),(58,14),(60,76),(75,76),(77,14),(85,8),(88,2)],0x7d2342)
        line(66,17,66,67,7,0xd4313c)
        line(64,18,64,67,2.7,0xff8652)
        line(55,11,80,11,2.5,gold)
        line(51,6,85,6,1,0xff7752)
        shape([(44,66),(43,110),(48,127),(64,134),(89,125),(93,71),(83,66)],0xae1639)
        shape([(43,73),(43,115),(54,126),(79,122),(80,72)],0xeb3b38)
        line(45,76,45,105,2,0xff9852)
        line(89,80,87,119,1.8,0xe64233)
        line(44,71,91,71,3.5,ink)
        line(44,72,91,72,2,gold)
        letter(62,91)
        // The leading edge disappears into this slot at x=43, y=110.
        shape([(42,106),(42,115),(79,116),(79,106)],ink)
        line(43,115,78,115,2.6,gold)
        line(43,106,78,106,2.1,0xf78e37)
        line(50,108,74,108,0.8,0x7e2924)
        shape([(39,121),(45,126),(48,135),(65,143),(83,139),(92,128),(96,123),(93,120)],0x722242)
        shape([(39,121),(50,136),(65,143),(76,136),(83,121)],0xdc3340)
        line(40,121,95,121,2.9,gold)
        line(49,130,55,136,2,cream)
        oval(65,142,5,5,ink)
        oval(65,143,4,4,gold)
        oval(64,144,2,2,cream)
    }

    func desk(_ action: PostAction) {
        let sort = action == .sort
        let trim = action == .reply ? 0x436d9d : sort ? 0xb63439 : jade
        let h: CGFloat = sort ? 90 : 78
        for x: CGFloat in [28,95] {
            shape([(x-6,2),(x-3,h-25),(x-6,h-6),(x+6,h-6),(x+3,h-25),(x+6,2)],0x7c3736)
            line(x-1,7,x-1,h-21,2,0xff9a4c)
            for y in [6,h-24] { line(x-4,y,x+4,y,2.3,gold) }
        }
        shape([(18,h-7),(28,h-22),(94,h-22),(104,h-7)],0x673239)
        shape([(33,h-6),(36,h-19),(86,h-19),(90,h-6)],trim)
        line(46,h-13,78,h-13,1.25,gold)
        flower(62,h-13,5.2,cream)
        shape([(14,h-7),(13,h),(22,h+3),(101,h+3),(108,h),(107,h-7)],0xb65a33)
        line(15,h,106,h,3.8,0xffcb72)
        line(17,h+1,99,h+1,1.3,cream)
        // Copper clasp and two deep pockets on the sorting bag.
        if sort {
            line(54,h+17,65,h+43,6,ink)
            line(65,h+43,89,h+43,6,ink)
            line(89,h+43,99,h+17,6,ink)
            line(65,h+43,89,h+43,3,gold)
            shape([(49,h+1),(51,h+25),(96,h+25),(101,h+1)],0x984534)
            letter(68,h+24)
            letter(80,h+21,seal:jade)
            shape([(48,h+3),(49,h+19),(98,h+19),(100,h+3)],0xc86636)
            line(50,h+17,97,h+17,2,0xffc57a)
            line(74,h+4,74,h+19,4.1,ink)
            oval(74,h+13,3,3,gold)
            for x: CGFloat in [56,92] { line(x,h+5,x,h+17,1.8,0x803337) }
            for i in 0...3 {
                let y = h+3+CGFloat(i)*2
                line(23,y,46,y,2,i.isMultiple(of: 2) ? cream : 0xb88454)
            }
        } else {
            // Ink bottle and a tied bundle of correspondence.
            shape([(51,h+2),(50,h+10),(55,h+14),(54,h+20),(63,h+20),
                   (62,h+14),(68,h+10),(67,h+2)],0x193052)
            line(55,h+17,63,h+17,2,gold)
            line(54,h+6,55,h+10,2,cream)
            for side: CGFloat in [80,89] { letter(side,h+11,seal:trim) }
            line(75,h+5,102,h+5,2.8,0xcc7727)
            line(92,h+5,92,h+18,1.5,gold)
        }
    }
}
