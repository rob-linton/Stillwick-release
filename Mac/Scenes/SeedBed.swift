import QuartzCore

/// A portable timber bed at the grower's feet. At the cut the ears vanish
/// in three groups, leaving the soil and short stubble in the same box.
@MainActor
final class SeedBed {
    let stage = CALayer()
    private let bed = CALayer()
    private let wheat = [CALayer(), CALayer(), CALayer()]
    private var current: ProductionShift?
    private var animated = false

    init(_ panel: StreetPanel) {
        stage.name = "Stillwick.SeedBed"
        stage.isHidden = true
        stage.bounds = CGRect(origin: .zero, size: StreetJourney.size(for: panel))
        stage.addSublayer(bed)
        bed.anchorPoint = CGPoint(x: 0.5, y: 0)
        bed.bounds = CGRect(x: 0, y: 0, width: 88, height: 37)
        for (i, tuft) in wheat.enumerated() {
            bed.addSublayer(tuft)
            tuft.anchorPoint = CGPoint(x: 0.5, y: 0)
            tuft.position = CGPoint(x: 18+i*26, y: 26)
            tuft.bounds = CGRect(x: 0, y: 0, width: 34, height: 56)
        }
    }

    func clear() {
        guard current != nil else { return }
        current = nil
        stage.isHidden = true
        for layer in wheat + [bed] {
            layer.contents = nil
            layer.removeAllAnimations()
        }
    }

    func show(_ route: ProductionRoute, at tick: Int, moving: Bool) {
        let job = route.job
        guard job.kind == .sow || job.kind == .harvest else { clear(); return }
        if current == job && animated && moving { return }
        current = job
        animated = moving
        let foot = route.lane.stop, scale = foot.height / 200
        stage.isHidden = false
        stage.zPosition = route.lane.z + 0.0005
        bed.position = CGPoint(x: foot.x + route.lane.approach * 69 * scale, y: stage.bounds.height-foot.y)
        bed.setAffineTransform(CGAffineTransform(scaleX: route.lane.approach * scale, y: scale))
        if bed.contents == nil { bed.contents = Self.stamp(grain: false) }
        let age = tick-job.start
        func fade(_ layer: CALayer, _ points: [(Int, Float)]) {
            layer.removeAllAnimations()
            for (a,b) in zip(points, points.dropFirst()) where a.0 <= age && age < b.0 {
                layer.opacity = a.1 + (b.1-a.1) * Float(age-a.0) / Float(b.0-a.0)
            }
            guard moving, age < points.last!.0 else { return }
            let values = CAKeyframeAnimation(keyPath: "opacity")
            values.values = points.map { $0.1 }
            let last = Double(points.last!.0)
            values.keyTimes = points.map { NSNumber(value: Double($0.0)/last) }
            values.duration = last/Double(VillageClock.rate)
            values.timeOffset = Double(age)/Double(VillageClock.rate)
            values.beginTime = layer.convertTime(CACurrentMediaTime(), from: nil)
            values.fillMode = .forwards
            values.isRemovedOnCompletion = false
            layer.add(values, forKey: "opacity")
        }
        fade(bed, [(0,0),(65,1),(1710,1),(1800,0)])
        for (i, tuft) in wheat.enumerated() {
            tuft.isHidden = job.kind != .harvest
            if tuft.isHidden { tuft.removeAllAnimations(); continue }
            if tuft.contents == nil { tuft.contents = wheat.first?.contents ?? Self.stamp(grain: true) }
            let cut = [705,900,1055][i]
            fade(tuft, [(0,1),(cut-6,1),(cut+8,0),(1800,0)])
        }
    }

    private static func stamp(grain: Bool) -> CGImage? {
        let w = grain ? 34 : 88, h = grain ? 56 : 37
        guard let c = CGContext(data: nil, width: w*3, height: h*3, bitsPerComponent: 8, bytesPerRow: 0,
                                space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        c.scaleBy(x: 3, y: 3)
        func line(_ x: CGFloat, _ y: CGFloat, _ end: CGFloat, _ top: CGFloat, _ weight: CGFloat, _ rgb: Int) {
            c.setStrokeColor(DayPalette.color(rgb))
            c.setLineWidth(weight)
            c.move(to: .init(x: x, y: y))
            c.addLine(to: .init(x: end, y: top))
            c.strokePath()
        }
        c.setLineCap(.round)
        if grain {
            for i in -2...2 {
                let x = 17+CGFloat(i)*5, y: CGFloat = i.isMultiple(of: 2) ? 45 : 52
                line(17,1,x,y,2.6,0x7d4421)
                line(17,1,x,y,1.2,0xfad342)
                for j in 0..<5 {
                    let t = y-CGFloat(j)*4-3
                    let dx: CGFloat = j.isMultiple(of: 2) ? -2.5 : 2.5
                    line(x,t,x+dx,t+4,3.6,0xd07919)
                    line(x,t+1,x+dx,t+5,2,0xffed89)
                }
            }
        } else {
            for (y,width,colour) in [(16,26,0x482232),(15,21,0xac512f),(29,10,0x552b2c),(23,4,0xffb657),
                                    (10,2,0xe48d40),(6,2,0x683530)] {
                line(15,CGFloat(y),73,CGFloat(y),CGFloat(width),colour)
            }
            for x: CGFloat in [12,44,76] {
                line(x,4,x,23,6,0x412034)
                line(x,6,x,23,3,0xd98e45)
                line(x,20,x,21,2,0xffefa3)
            }
            for i in 1...12 {
                let x = CGFloat(i*6+5)
                line(x,28,x+2,i.isMultiple(of: 3) ? 35 : 33,1.6,0x94af46)
            }
        }
        return c.makeImage()
    }
}
