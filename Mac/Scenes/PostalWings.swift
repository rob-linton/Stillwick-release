import CoreGraphics

extension StoryInk {
    /// Ribbed mica blades, with a folded leading edge and a pinned tip.
    static func dragonfly(_ far: Bool) -> CGImage? {
        drawing(CGSize(width:126,height:52)) { p in
            p.c.translateBy(x:55,y:20)
            let vane = CGMutablePath()
            vane.move(to:CGPoint(x:-3,y:5))
            vane.addCurve(to:CGPoint(x:-109,y:25),control1:CGPoint(x:-32,y:20),control2:CGPoint(x:-87,y:34))
            vane.addCurve(to:CGPoint(x:-46,y:-11),control1:CGPoint(x:-132,y:15),control2:CGPoint(x:-70,y:-11))
            vane.addQuadCurve(to:CGPoint(x:-2,y:-5),control:CGPoint(x:-16,y:-11))
            vane.closeSubpath()
            p.c.saveGState()
            p.c.setAlpha(far ? 0.91 : 0.97)
            let colors = far ? [0x173248,0x25839c,0xb5edee,0x75bcca] :
                [0x4284a2,0x74ccc9,0xecffff,0x9bd6ee,0xfffbcc]
            p.wash(vane,colors,edge:1.9)
            p.c.addPath(vane)
            p.c.clip()
            for j in 0...5 {
                let x = -CGFloat(j)*14-20
                p.line(x,x * -0.13-3,x-25,-17,1.2,0x205372)
                p.line(x-1,x * -0.13-3,x-26,-17,0.6,p.cream)
                p.line(x,1-x * 0.13,x-36,30,1.05,0x28748f)
            }
            p.pipe(-4,2,-110,20,1.65)
            p.line(-51,15,-94,24,2.3,p.cream)
            p.c.restoreGState()
            p.pipe(-41,5,-8,0,3)
            p.eyelet(-35,4.5,2.6)
            p.eyelet(-7,0,4.5)
        }
    }

    static func crank() -> CGImage? {
        drawing(CGSize(width:30,height:30)) { p in
            p.c.translateBy(x:0, y:15)
            for _ in 0..<10 {
                p.line(0,0,0,13,4.2,p.ink)
                p.line(0,0,0,12.5,2.4,p.gold)
                p.c.rotate(by:.pi/5)
            }
            p.burnish(0,0,11,11,gilt)
            p.burnish(0,0,8.8,8.8,marine)
            for _ in 0..<5 {
                p.pipe(0,0,0,9,1.2)
                p.c.rotate(by:.pi*0.4)
            }
            p.eyelet(0,0,4)
            p.eyelet(0,5,1.7)
        }
    }

    /// Silk lift cell for infrequent heavy deliveries. The diagonals and
    /// wire hoops belong to the ship. They never stretch with the cable.
    static func ballast() -> CGImage? {
        drawing(CGSize(width:226,height:155)) { p in
            for side: CGFloat in [-1,1] {
                for x: CGFloat in [38,79] {
                    p.pipe(x*side,98,side*x*0.86,3,1.7)
                    p.line(x*side,94,-x*side*0.42,3,1.1,0x60303c)
                }
            }
            let silk = CGPath(ellipseIn:CGRect(x:-103,y:57,width:206,height:92),transform:nil)
            p.wash(silk,[0x6f3540,0xb34c31,0xffb73a,0xffdc81,0xffffc0,0xfcab43],edge:2)
            p.c.saveGState()
            p.c.addPath(silk)
            p.c.clip()
            for side: CGFloat in [-1,1] {
                p.burnish(115*side,103,42,77,scarlet)
                p.pipe(73*side,84,76*side,121,1.6)
                for j in 1...4 {
                    let x = CGFloat(j) * side * 22
                    let rib = CGMutablePath()
                    rib.move(to:CGPoint(x:x*0.85,y:56))
                    rib.addCurve(to:CGPoint(x:x*0.85,y:150), control1:CGPoint(x:x*1.16,y:89),
                                 control2:CGPoint(x:x*1.16,y:120))
                    for (w,tone): (CGFloat,Int) in [(2.8,0x7a392a),(1.0,0xffe689)] {
                        p.c.addPath(rib)
                        p.c.setLineWidth(w)
                        p.c.setStrokeColor(DayPalette.color(tone))
                        p.c.strokePath()
                    }
                }
                p.line(33*side,127,59*side,125,2.4,p.cream)
            }
            p.pipe(-102,94,102,94,1.4)
            for i in -5...5 { p.eyelet(CGFloat(i)*17,94,2.1) }
            p.c.restoreGState()
            p.burnish(0,104,24,24,gilt)
            p.burnish(0,104,21,21,scarlet)
            p.letter(0,104,14)
            for side: CGFloat in [-1,1] { p.burnish(102*side,103,6,11,gilt) }
        }
    }
}
