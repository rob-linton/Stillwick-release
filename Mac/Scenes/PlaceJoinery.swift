import CoreGraphics

extension StoryInk {
    /// Seat and two armrests share their height with PlaceWorker poses.
    func parkBench(_ art: PlaceInk) {
        for s: CGFloat in [-1,1] {
            panel(75*s-5,11,10,85,Self.marine)
            for color in [ink,0x1d655f,0x89cf9c] {
                let w: CGFloat = color == ink ? 11 : color == 0x1d655f ? 7 : 1.5
                arch(s*61,44,s*98,46,s*87,7,w,color)
                arch(s*69,44,s*57,3,s*89,15,w,color)
                if art.done { arch(s*79,68,s*106,78,s*88,49,w,color) }
            }
            panel(86*s-11,1,22,6,art.bronze)
            eyelet(74*s,24,6)
        }
        board(-99,40,198,13,art)
        guard art.step > 1 else { return }
        shape([(-99,52),(-89,61),(89,61),(99,52)],art.wood[3])
        line(-92,56,92,56,1.4,art.wood[0])
        for y: CGFloat in [66,80,94] where y != 80 || art.wear < 3 {
            board(-91,y,182,12,art)
            for x: CGFloat in [-76,76] { eyelet(x,y+6,2.2) }
        }
        guard art.done else { return }
        for s: CGFloat in [-1,1] {
            eyelet(s*87,47,3)
            eyelet(s*76,108,4)
            pipe(8*s,94,32*s,102,2)
            pipe(6*s,94,20*s,100,2)
        }
        burnish(0,96,11,11,art.bronze)
        oval(0,96,8,8,0x115464)
        flower(0,96,6,cream)
    }

    func landing(_ art: PlaceInk) {
        for x: CGFloat in [-82,-18,82] {
            panel(x-9,3,18,art.step == 1 ? 48 : 72,art.wood)
            let top: CGFloat = art.step == 1 ? 51 : 75
            burnish(x,top,9,3,art.bronze)
            for i: CGFloat in [0,4,8] { pipe(x-10,top-i-5,x+10,top-i-5,2.5) }
        }
        if art.step > 1 {
            let slack: CGFloat = art.wear >= 2 ? 15 : 35
            arch(-82,61,-49,slack,-18,61,5,ink)
            arch(-82,61,-49,slack,-18,61,2.8,0xf4bb62)
            if art.wear < 3 {
                arch(-18,61,30,slack,82,61,5,ink)
                arch(-18,61,30,slack,82,61,2.8,0xf4bb62)
            }
        }
        board(-97,9,194,11,art)
        for i in 0..<(art.step == 1 ? 3 : 12) {
            let a = CGFloat(i)*16-96, b = a*0.9
            shape([(a,19),(b,41),(b+14,41),(a+16,19)],art.wood[i%2+2])
            line(a+3,20,b+3,39,1,art.wood[1])
            oval(a+9,24,1.5,1,ink)
        }
        guard art.done else { return }
        // A painted lifebuoy against the end post.
        c.setLineCap(.butt)
        for i in 0..<8 {
            let a = CGFloat(i) * .pi/4
            for w: CGFloat in [11,7] {
                c.setStrokeColor(DayPalette.color(w > 8 ? ink : i.isMultiple(of:2) ? cream : 0xf1442a))
                c.setLineWidth(w)
                c.addArc(center: .init(x:57,y:49),radius:16,startAngle:a,endAngle:a + .pi/4,clockwise:false)
                c.strokePath()
            }
        }
    }

    func bookHouse(_ art: PlaceInk) {
        panel(-15,2,30,126,art.wood)
        panel(-25,2,50,10,Self.marine)
        panel(-20,10,40,9,art.bronze)
        panel(-20,56,40,9,Self.marine)
        for s: CGFloat in [-1,1] {
            pipe(14*s,41,39*s,68,5)
            panel(s*49-4,63,8,87,art.wood)
            line(s*49,65,s*49,149,1.4,cream)
        }
        for y: CGFloat in [63,103,143] { board(-56,y,112,8,art) }
        if art.step == 1 { return }
        // Ridge tiles frame a sunlit gable.
        shape([(-55,150),(0,184),(55,150)],0xf1bb70)
        for s: CGFloat in [-1,1] {
            arch(0,186,47*s,149,66*s,154,13,ink)
            arch(0,186,47*s,149,66*s,154,9,0x14475c)
            arch(0,189,47*s,152,66*s,157,2.5,0x5fdbd0)
            arch(0,181,47*s,144,66*s,149,2,gold)
            eyelet(64*s,154,4)
        }
        eyelet(0,189,6)
        burnish(0,162,9,9,Self.crystal)
        for y: CGFloat in [70,110] {
            panel(-45,y,90,33,[0x4b2b38,0x201d2f])
            guard art.done else { continue }
            for i in 0..<(art.wear >= 2 ? 6 : 9) {
                let x = CGFloat(i)*9-40, h = 20+5*sin(CGFloat(i)*1.6+y)
                let colors = [Self.scarlet,Self.marine,art.bronze,Self.crystal]
                let tone = colors[(i+Int(y)/40)%4]
                panel(x,y+1,8,h+4,tone,radius:1,edge:0.8)
                for d in [3,h] { line(x+1,y+d,x+7,y+d,1.2,cream) }
            }
            line(-34,y+30,-42,y+22,1.6,cream)
        }
        eyelet(49,106,4.5)
        if art.done { flower(-43,62,7,0xff6b59) }
    }

    func breadSign(_ art: PlaceInk) {
        for s: CGFloat in [-1,1] {
            line(47*s,4,0,119,11,ink)
            line(47*s,4,0,119,8,art.wood[2])
            panel(47*s-10,2,20,7,Self.marine)
        }
        board(-50,28,100,11,art)
        panel(-8,23,16,135,art.wood)
        board(-54,141,108,10,art)
        if art.step == 1 { return }
        for x: CGFloat in [-40,40] {
            pipe(x,112,x,146,3)
            eyelet(x,146,4)
        }
        for s: CGFloat in [-1,1] {
            arch(7*s,151,18*s,174,34*s,152,4.8,ink)
            arch(7*s,151,18*s,174,34*s,152,2.4,gold)
        }
        eyelet(0,159,9)
        burnish(0,94,66,38,art.bronze)
        burnish(0,94,60,32,Self.marine)
        oval(0,94,56,29,0x143d49)
        if !art.done { return }
        burnish(0,96,37,19,[0x943b2c,0xd97526,0xffcb5b,cream])
        for i: CGFloat in [-1,0,1] {
            let x = i*16
            arch(x-6,112,x+1,111,x+7,100,4,0xaa4930)
            arch(x-6,112,x+1,110,x+6,100,1.8,cream)
        }
        for s: CGFloat in [-1,1] {
            arch(3*s,71,45*s,76,49*s,100,1.7,gold)
            for i: CGFloat in [0,1,2,3,4] {
                let x = (17+i*7)*s, y = 74+i*i
                line(x,y,x+7*s,y-1,3,gold)
                line(x,y,x+s,y+6,3,cream)
            }
        }
    }
}
