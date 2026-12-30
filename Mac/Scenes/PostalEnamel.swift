import CoreGraphics

/// Pen lines, rounded brass, enamel and the paper seal. All artist
/// coordinates are local points with a bottom-centre origin.
extension StoryInk {
    static let gilt = [0x783227,0xe3892f,0xffdc79,0xfffac7,0xf49630]
    static let scarlet = [0x57183b,0x9b1533,0xed4236,0xff8250,0xe12726]
    static let marine = [0x193349,0x165268,0x139798,0x77e6c6,0x327c83]
    static let crystal = [0x252d49,0x155470,0x31adc3,0xbff8eb,0x82ecde]

    func wash(_ shape: CGPath, _ tones: [Int], across: Bool = false, edge: CGFloat = 1.55) {
        let area = shape.boundingBoxOfPath
        c.saveGState()
        c.addPath(shape)
        c.clip()
        if let gradient = CGGradient(colorsSpace: nil,colors: tones.map { DayPalette.color($0) } as CFArray,
                                     locations: nil) {
            let to = across ? CGPoint(x:area.maxX,y:area.minY) : CGPoint(x:area.minX,y:area.maxY)
            c.drawLinearGradient(gradient,start:area.origin,end:to,options:[])
        }
        c.restoreGState()
        if edge > 0 {
            c.addPath(shape)
            c.setLineWidth(edge)
            c.setStrokeColor(DayPalette.color(ink))
            c.strokePath()
        }
    }

    func burnish(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ tones: [Int]) {
        wash(CGPath(ellipseIn:CGRect(x:x-w,y:y-h,width:2*w,height:2*h), transform:nil),tones,edge:1.2)
    }

    func pipe(_ x: CGFloat, _ y: CGFloat, _ u: CGFloat, _ v: CGFloat, _ width: CGFloat) {
        line(x,y,u,v,width+1.9,ink)
        line(x,y,u,v,width,0xdd712b)
        line(x-0.3,y+0.4,u-0.3,v+0.4,width*0.56,0xffdd80)
        line(x-0.4,y+0.6,u-0.4,v+0.6,width*0.20,cream)
    }

    func eyelet(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) {
        oval(x,y,r+0.65,r+0.65,ink)
        oval(x,y,r,r,0xb95728)
        oval(x-0.2,y+0.35,r*0.87,r*0.75,0xffc04c)
        oval(x-r*0.25,y+r*0.36,r*0.38,r*0.30,cream)
    }

    func letter(_ x: CGFloat, _ y: CGFloat, _ size: CGFloat) {
        shape([(x-size,y-size*0.6),(x-size,y+size*0.6),(x+size,y+size*0.6),(x+size,y-size*0.6)],cream)
        for side: CGFloat in [-1,1] {
            line(x,y-0.8,x+size*side,y+size*0.55,1.2,0x9d4f2d)
            line(x+size*side*0.36,y,x+size*side,y-size*0.55,0.6,0xd39554)
        }
        oval(x,y-0.8,size*0.24,size*0.23,0xb02936)
        oval(x-0.36,y-0.23,size*0.13,size*0.11,0xff833a)
    }
}
