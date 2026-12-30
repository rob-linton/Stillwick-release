import CoreGraphics

/// A cedar roll-top with inset staggered seams, linen webbing and a small
/// brass pull. The painter only runs when the shop first needs its door.
enum ShutterInk {
    static func paint(width: CGFloat, height: CGFloat, tint: Int) -> CGImage? {
        guard let c = CGContext(data: nil, width: Int(width * 2), height: Int(height * 2),
                                bitsPerComponent: 8, bytesPerRow: 0,
                                space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        c.scaleBy(x: 2, y: 2)
        func strip(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ ink: Int) {
            c.setFillColor(DayPalette.color(ink))
            c.fill(CGRect(x: x, y: y, width: w, height: h))
        }
        func bead(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ ink: Int) {
            c.setFillColor(DayPalette.color(ink))
            c.fillEllipse(in: CGRect(x: x-r, y: y-r, width: 2*r, height: 2*r))
        }
        strip(0, 0, width, height, 0x392339)
        let boards = Int(height/12)
        for i in 0..<boards {
            let step = height/CGFloat(boards)
            let y = CGFloat(i)*step
            let fill = [0x8b5035,0x80412d,0x925738,0x77412f][(i*3 + i/3)%4]
            strip(0, y+1.1, width, step-1.1, fill)
            strip(0, y+step-1, width, 1, 0xe1a667)
            strip(0, y+1, width, 1.6, 0x5d3328)
            let x = CGFloat((i*37+2)%83)/100*width
            strip(x, y+4, width*0.28, 0.73, 0x653c2c)
            strip(x+3, y+5.2, width*0.13, 0.6, 0xcf854e)
        }
        for x in [CGFloat(9),width-9] {
            strip(x-6, 0, 12, height, 0x422b35)
            strip(x-4.7, 0, 9.4, height, tint)
            strip(x-3.7, 0, 1, height, 0xf4c36e)
            for j in 0...4 {
                let y = CGFloat(j)*height/5+9
                bead(x,y,3,0x4c281b)
                bead(x,y,2.25,0xe89c37)
                bead(x-0.5,y+0.8,1.13,0xffed9a)
            }
        }
        let glaze = CGGradient(colorsSpace: c.colorSpace!,
            colors: [DayPalette.color(0x301928, 0.63),DayPalette.color(0x602317, 0.08)] as CFArray,
            locations: [0, 1])!
        c.drawLinearGradient(glaze, start: CGPoint(x: 0, y: height), end: CGPoint(x: 0, y: height * 0.31),
                             options: [.drawsAfterEndLocation])
        strip(0, 0, width, 8, 0x412734)
        strip(0, 2, width, 5, 0x995734)
        strip(0, 6, width, 1, 0xffcd72)
        let center = width/2
        for (r, color) in [(15,0x372433),(13,0xd68b42),(11,0x603124),(9,tint)] {
            bead(center,23,CGFloat(r),color)
        }
        c.saveGState()
        c.translateBy(x: center, y: 23)
        c.setFillColor(DayPalette.color(0xffcf68))
        for _ in 0..<5 {
            c.fillEllipse(in: CGRect(x: -1.9, y: 0, width: 3.8, height: 7.7))
            c.rotate(by: 2 * .pi/5)
        }
        c.restoreGState()
        bead(center,23,2,0xfff6cc)
        return c.makeImage()
    }
}
