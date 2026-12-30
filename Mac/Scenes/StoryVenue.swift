import AppKit

/// A table, a seasonal painting and one small light. The hour already has
/// deadlines at both ends of the setting, with no extra alarms for light.
@MainActor final class StoryVenue {
    let stage = CALayer()
    private let table = CALayer(), backdrop = CALayer(), light = CALayer()
    private var placed = false

    init() {
        stage.name = "Stillwick.Festival"
        stage.isHidden = true
        for detail in [backdrop, light, table] {
            detail.anchorPoint = CGPoint(x: 0.5, y: 0)
            stage.addSublayer(detail)
        }
    }

    func clear() {
        placed = false
        stage.isHidden = true
        stage.removeAllAnimations()
        for detail in [backdrop, light, table] {
            detail.contents = nil
            detail.removeAllAnimations()
        }
    }

    func show(_ march: FamilyMarch, at tick: Int, moving: Bool) {
        guard let kind = march.scene.story, kind == .tea || kind.gathering else { return }
        let offset = tick - march.scene.start - 620
        guard (0..<540).contains(offset) else {
            if !stage.isHidden { clear() }
            return
        }
        if placed && moving { return }
        placed = moving
        stage.isHidden = false
        stage.zPosition = march.lane.z - 0.015
        let mark = march.lane.counter
        let unit = mark.height / 200, ground = StreetJourney.size(for: march.scene.panel).height-mark.y
        func put(_ layer: CALayer, _ size: CGSize, _ height: CGFloat, _ image: @autoclosure () -> CGImage?) {
            if layer.contents == nil { layer.contents = image() }
            layer.bounds = CGRect(x: 0, y: 0, width: size.width*unit, height: size.height*unit)
            layer.position = CGPoint(x: mark.x, y: ground + height*unit)
        }
        if kind != .lanterns {
            put(table, CGSize(width: TeaTableInk.width, height: TeaTableInk.height), 0, TeaTableInk.image())
        }
        if kind.gathering {
            put(backdrop, StoryInk.size, 0, StoryInk.venue(kind))
        }

        stage.removeAllAnimations()
        light.removeAllAnimations()
        let u = Double(offset)/540
        let fade = min(1, 10 * min(u, 1-u))
        stage.opacity = Float(fade)
        func vary(_ layer: CALayer, _ values: [Double], _ times: [NSNumber]? = nil) {
            guard moving else { return }
            let a = CAKeyframeAnimation(keyPath: "opacity")
            a.values = values
            a.keyTimes = times
            a.duration = Double(540)/Double(VillageClock.rate)
            a.timeOffset = u*a.duration
            a.beginTime = layer.convertTime(CACurrentMediaTime(), from: nil)
            a.fillMode = .forwards
            a.isRemovedOnCompletion = false
            a.preferredFrameRateRange = CAFrameRateRange(minimum: 12, maximum: 30, preferred: 24)
            layer.add(a, forKey: "opacity")
        }
        vary(stage, [0,1,1,0], [0,0.1,0.9,1])
        if kind == .lanterns || kind == .fireside {
            put(light, CGSize(width: 126, height: 126), kind == .lanterns ? 161 : 64, StoryInk.firelight())
            let rhythm = kind == .lanterns ? 3.0 : 17.0
            func glow(_ t: Double) -> Double { 0.65 + 0.15*sin(t*rhythm*5) + 0.12*cos(t*rhythm*7.2) }
            light.opacity = Float(glow(u))
            vary(light, (0...108).map { glow(Double($0)/108) })
        }
    }
}
