import Foundation
import QuartzCore

/// Above the steps, the gap between the two wooden leaves widens as
/// somebody passes into the hall. Keep the hanging shop cloth in front.
struct SlidingDoor {
    let frame: CGRect
    let hour: Int
    let delay: Double

    init(_ panel: StreetPanel) {
        switch panel {
        case .market:
            frame = CGRect(x: 572, y: 463, width: 28, height: 51)
            hour = 8; delay = 0.31
        case .west:
            frame = CGRect(x: 579, y: 396, width: 27, height: 72)
            hour = 17; delay = 0.28
        case .east:
            frame = CGRect(x: 1033, y: 435, width: 21, height: 40)
            hour = 19; delay = 0.34
        }
    }

    func reveal(on stage: CALayer, scale: CGFloat, bundle: Bundle, time: RoomTime) {
        let w = frame.width, h = frame.height
        let hall = CALayer()
        hall.name = "Stillwick.Hall"
        hall.bounds = CGRect(x: 0, y: 0, width: w, height: h)
        hall.position = CGPoint(x: frame.midX * scale, y: stage.bounds.height - frame.midY * scale)
        hall.setAffineTransform(CGAffineTransform(scaleX: scale, y: scale))
        hall.masksToBounds = true
        stage.addSublayer(hall)
        let door = CALayer()
        door.frame = hall.bounds
        door.backgroundColor = DayPalette.color(0x190f21)
        hall.mask = door
        let stops = [0,delay,delay+0.03,delay+0.07,delay+0.24,delay+0.29,delay+0.31,1]
        time.move(door, "transform.scale.x", [0,0,0.38,1,1,0.18,0,0], stops)
        let warmth = CAGradientLayer()
        warmth.frame = hall.bounds
        warmth.colors = [0x3f2029,0x995138,0xffc579,0xffe2a4,0x834231,0x49262d].map { DayPalette.color($0) }
        warmth.locations = [0,0.24,0.46,0.67,0.72,1]
        hall.addSublayer(warmth)
        for column: CGFloat in [0.08,0.27,0.32,0.81,0.88] {
            let strip = CALayer()
            strip.frame = CGRect(x: w*column, y: 0, width: 0.9, height: h)
            strip.backgroundColor = DayPalette.color(0x492328,0.65)
            hall.addSublayer(strip)
        }
        HallWalk.cross(hall, bundle: bundle, delay: delay, time: time)
        let shade = CAGradientLayer()
        shade.frame = hall.bounds
        shade.colors = [DayPalette.color(0x442035,0),DayPalette.color(0x2c202b,0.88)]
        shade.locations = [0.78,1]
        hall.addSublayer(shade)
    }
}
