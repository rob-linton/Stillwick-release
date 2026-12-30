import CoreGraphics

extension StoryInk {
    static func mailGarden() -> CGImage? {
        drawing(CGSize(width:150,height:144)) { p in
            p.c.translateBy(x:0,y:72)
            p.shape([(-62,0),(-39,-26),(-17,-31),(-3,-52),(25,-25),(45,-21),(63,1)],0x194765)
            p.shape([(-21,-30),(-3,-48),(17,-28),(-4,-8)],0x4aacaf)
            p.shape([(-35,-7),(-11,-30),(-18,-31),(-44,-10)],0x376c86)
            p.pipe(-55,-5,57,-5,2)
            p.pipe(-23,-27,19,-27,2)
            p.burnish(-2,-33,5,5,crystal)
            p.burnish(0,0,65,9,[0x1b594f,0x459a49,0xd4e83c])
            p.line(20,4,23,28,5,0x574738)
            p.line(22,23,6,35,3,0x665744)
            p.line(21,25,44,39,4,0x665744)
            for i in 0..<24 {
                let a = CGFloat(i) * 2.4
                let x: CGFloat = 26 + sin(a)*23
                let y = 39 + cos(a*1.7)*11
                let pink = [0x813455,0xcf5083,0xfa92b4,0xffdcdf]
                p.oval(x,y,15.3,10.1,pink[0])
                p.oval(x,y+3,15.2,9.3,pink[(i%2)+1])
                p.oval(x-2,y+6,11.5,6,pink[2])
                p.oval(x-4,y+9,6,3,pink[3])
            }
            p.shape([(-42,4),(-40,25),(-9,25),(-8,4)],0xffdd89)
            for x: CGFloat in [-40,-25,-10] { p.line(x,5,x,24,3.3,0x813635) }
            p.line(-43,17,-8,17,2,p.ink)
            p.shape([(-50,21),(-25,41),(0,22),(-23,25)],0x206177)
            p.pipe(-51,21,-25,27,1.7)
            p.pipe(-25,27,0,22,1.7)
            p.pipe(-25,39,-25,47,2.6)
            p.eyelet(-25,48,2.3)
            for n in -7...7 {
                let x = CGFloat(n)*8.7, y = 1+cos(x)*3.5
                p.oval(x,y,8.3,5.8,0x075950)
                p.oval(x-1,y+3,8,4.4,0x77b736)
                p.oval(x-2,y+5,4,2.4,0xe8ff70)
            }
        }
    }

    static func wisteria() -> CGImage? {
        drawing(CGSize(width:18,height:54)) { p in
            p.line(0,54,0,7,1.5,0x126866)
            for i in 0...8 {
                let x = CGFloat(i%2)*6-3, y = CGFloat(i)*5+7
                p.oval(x,y,3.4,4,i>6 ? 0x719526 : 0x7053ab)
                p.oval(x,y+1,2,3,i>6 ? 0xe7fb6d : 0xd6bfee)
            }
        }
    }

    static func mailSail() -> CGImage? {
        drawing(CGSize(width:100,height:82)) { p in
            p.burnish(1,47,45,24,[0x47314b,0xb44236,0xff9b42,0xffdc8b,0xe57742])
            for i in -2...2 {
                let x = CGFloat(i)*14
                p.line(x,50,x*0.76,22,1.2,0x51324b)
                p.line(x,50,x*0.76,68,1.1,0x836668)
                p.eyelet(x,41,1.8)
            }
            p.pipe(-39,25,16,25,2)
            p.shape([(-29,25),(-17,13),(17,12),(33,25)],0x134a5a)
            for i in -2...2 { p.oval(CGFloat(i)*7,19,1.9,2.3,p.cream) }
            p.letter(0,48,8)
        }
    }
}
