import ImageIO
import QuartzCore

/// Four complete strides, with one cycle on a small sheet. Clip at the
/// opening and release the entire sheet whenever the street settles.
enum HallWalk {
    static func cross(_ hall: CALayer, bundle: Bundle, delay: Double, time: RoomTime) {
        let phase = Double(time.tick % NeighbourShift.duration) / Double(NeighbourShift.duration)
        let start = delay + 0.078, span = 4.0/30.0
        guard phase < start + span, time.moving || phase >= start,
              let url = bundle.url(forResource: "Hall", withExtension: "png"),
              let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let sheet = CGImageSourceCreateImageAtIndex(source, 0, nil),
              sheet.width == 504, sheet.height == 648 else { return }
        let h = hall.bounds.height * 0.88, w = h * 112 / 216
        let actor = time.layer(hall, sheet, w, h, 0, h/2)
        actor.name = "Stillwick.HallWalker"
        let distance = max(h*1.6, hall.bounds.width + w)
        let x = (hall.bounds.width-distance)/2
        time.move(actor, "position.x", [x,x,x+distance,x+distance], [0,start,start+span,1])
        func frame(_ i: Int) -> CGRect {
            CGRect(x: CGFloat(i%6)/6, y: CGFloat((i%24)/6)/4, width: 1.0/6, height: 0.25)
        }
        let moment = Int(max(0, (phase-start)/span * 96))
        actor.contentsRect = frame(moment)
        guard time.moving else {
            // Redraw the held crop so it cannot retain the parent buffer.
            let rect = frame(moment).applying(CGAffineTransform(scaleX: 504, y: 648))
            if let cel = sheet.cropping(to: rect),
               let c = CGContext(data: nil, width: 84, height: 162, bitsPerComponent: 8, bytesPerRow: 0,
                 space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) {
                c.draw(cel, in: CGRect(x: 0, y: 0, width: 84, height: 162))
                actor.contents = c.makeImage()
                actor.contentsRect = CGRect(x: 0, y: 0, width: 1, height: 1)
            }
            return
        }
        let motion = CAKeyframeAnimation(keyPath: "contentsRect")
        motion.values = (0..<24).map { NSValue(rect: frame($0)) }
        motion.calculationMode = .discrete
        motion.duration = 1
        motion.repeatCount = 4
        motion.beginTime = actor.convertTime(CACurrentMediaTime(), from: nil) + max(0,start-phase)*30
        motion.timeOffset = max(0, phase-start)*30
        actor.add(motion, forKey: "stride")
    }
}
