import CoreGraphics
import Foundation

extension StoryInk {
    static func firelight() -> CGImage? {
        drawing(CGSize(width: 126, height: 126)) { pen in
            let center = CGPoint(x: 0, y: 63)
            let glow = [DayPalette.color(0xfffdb4, 0.9), DayPalette.color(0xffa334, 0.4),
                        DayPalette.color(0xff6420, 0)]
            if let colors = CGGradient(colorsSpace: nil, colors: glow as CFArray, locations: [0,0.36,1]) {
                pen.c.drawRadialGradient(colors, startCenter: center, startRadius: 0,
                                         endCenter: center, endRadius: 62, options: [])
            }
        }
    }

    static func venue(_ kind: StoryKind) -> CGImage? {
        drawing(size) { pen in
            if kind == .fireside { pen.stove(); return }
            for x: CGFloat in [-212,212] {
                pen.line(x,14,x,279,8,pen.ink)
                pen.line(x,14,x,279,5,0xab542b)
                pen.line(x-1,14,x-1,277,1.6,pen.gold)
                for y: CGFloat in [25,168,253,272] {
                    pen.line(x-6,y,x+6,y,5,pen.ink)
                    pen.line(x-6,y,x+6,y,3.2,pen.gold)
                }
                pen.oval(x,279,7,7,pen.ink)
                pen.oval(x,280,5,5,pen.gold)
                pen.oval(x-1,281,2,2,pen.cream)
            }
            pen.garland(kind)
            if kind == .feast { pen.harvest() }
        }
    }

    private func garland(_ kind: StoryKind) {
        func y(_ x: CGFloat) -> CGFloat { 247+23*(x/212)*(x/212) }
        for i in -10...9 {
            let x = CGFloat(i)*21.2
            line(x,y(x),x+21.2,y(x+21.2),3.5,ink)
            line(x,y(x)+0.7,x+21.2,y(x+21.2)+0.7,1.3,gold)
        }
        switch kind {
        case .picnic:
            for n in -23...23 {
                let x = CGFloat(n)*9.0, h = y(x) + sin(CGFloat(n)*1.93)*4
                line(x,h,x+12,h+9,6,0x407548)
                line(x,h,x-6,h-8,5,0x86b049)
                flower(x,h,8+CGFloat(n%3),n.isMultiple(of: 4) ? 0xff826b : 0xffbac3)
                if n.isMultiple(of: 6) {
                    for z: CGFloat in [11,19,25] { flower(x+sin(z),h-z,6-z/9,cream) }
                }
            }
        case .feast:
            for n in -9...9 {
                let x = CGFloat(n)*21, h = y(x)
                let cloth = [0xc33836,0xf7b348,0x258689,0xec7434][abs(n)%4]
                shape([(x-10,h),(x+10,h),(x+4,h-23)],cloth)
                line(x-6,h-3,x+4,h-3,1.8,cream)
                oval(x+1,h-9,2.8,2.8,cream)
            }
        default:
            for n in -4...4 {
                let x = CGFloat(n)*48, h = y(x)-23 - CGFloat(abs(n)%2)*6
                lantern(x,h,n.isMultiple(of: 2))
            }
        }
    }

    private func lantern(_ x: CGFloat, _ y: CGFloat, _ red: Bool) {
        line(x,y-25,x,y+23,1.5,ink)
        line(x,y-21,x,y-28,3.3,red ? 0xdd4240 : jade)
        oval(x,y,15,18,ink)
        oval(x,y,13.8,16.8,red ? 0xe73a28 : 0xf39132)
        oval(x-1,y,10,15,red ? 0xff9433 : 0xffd75a)
        oval(x-2,y,8,12,cream)
        for i: CGFloat in [-12,-8,-4,0,4,8,12] {
            let w = 14-i*i/32
            line(x-w,y+i,x+w,y+i,0.8,red ? 0xd7582c : 0xca6d28)
        }
        for sign: CGFloat in [-1,1] {
            line(x-7,y+sign*16,x+7,y+sign*16,4,ink)
            line(x-6,y+sign*16,x+6,y+sign*16,1.5,gold)
        }
        flower(x,y,5,red ? 0xf34b36 : cream)
    }

    private func harvest() {
        for sign: CGFloat in [-1,1] {
            let x = sign*213
            for n in -3...3 {
                let t = CGFloat(n)*5
                line(x,12,x+t,96+t,2,0xc38131)
                for i: CGFloat in [66,72,78,84,90] {
                    line(x+t,i+t,x+t+4,i+t+6,4,0xffcd52)
                    line(x+t,i+t,x+t-5,i+t+5,3,0xe59d20)
                }
            }
            shape([(x-20,8),(x-24,59),(x+24,59),(x+20,8)],0xa8492b)
            for h: CGFloat in [13,31,47,57] { line(x-21,h,x+21,h,3,gold) }
            if let fruit = TradeInk.basket(6, fish: 0, bakery: sign == 1).image() {
                c.draw(fruit, in: CGRect(x: x-28, y: 3, width: 56, height: 40))
            }
        }
    }

    private func stove() {
        line(22,165,22,244,14,ink)
        line(22,165,22,244,10,0x8d4642)
        line(20,165,20,244,3,0xdc8451)
        for y: CGFloat in [202,227,237] { line(14,y,30,y,3,gold) }
        shape([(5,244),(22,255),(39,244)],jade)
        for x: CGFloat in [-21,21] { line(x,19,x,88,9,ink) }
        shape([(-35,47),(-40,155),(-25,180),(25,180),(40,155),(35,47)],0x6d353a)
        line(-33,62,-36,151,3,0xe28c5d)
        for h: CGFloat in [68,153,162] {
            line(-40,h,40,h,7,ink)
            line(-40,h,40,h,4,gold)
        }
        oval(0,120,29,31,ink)
        oval(0,120,24,26,0xb5332b)
        for x: CGFloat in [-12,-2,10] {
            oval(x,111,7,12,0xff8620)
            line(x,111,x+6,133+x/2,5,gold)
            line(x,111,x+1,123,4,cream)
        }
        for x: CGFloat in [-12,0,12] { line(x,97,x,143,3.5,ink) }
        oval(29,147,4,4,gold)
        line(-34,181,34,181,4,cream)
    }
}
