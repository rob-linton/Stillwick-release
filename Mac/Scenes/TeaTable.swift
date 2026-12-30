import QuartzCore

/// One small still between the seated pair. Both chairs and both cups
/// belong to their respective actors. No timer runs for a place setting.
@MainActor final class TeaTable {
    let stage = CALayer()
    private let layer = CALayer()
    private var showing: NeighbourPlan.Booking?
    private var fading = false

    init() {
        stage.name = "Stillwick.TeaTable"
        stage.isHidden = true
        stage.addSublayer(layer)
        layer.anchorPoint = CGPoint(x: 0.5, y: 0)
    }

    func update(_ host: NeighbourPlan.Booking?, at tick: Int, moving: Bool) {
        guard let host, (660..<1140).contains(tick-host.shift.start) else {
            if !stage.isHidden {
                layer.removeAllAnimations()
                layer.contents = nil
                stage.isHidden = true
            }
            showing = nil
            return
        }
        if moving && host == showing && fading { return }
        let lane = host.site.lane, mark = lane.counter, scale = mark.height / 200
        let height = StreetJourney.size(for: lane.panel).height
        if layer.contents == nil { layer.contents = TeaTableInk.image() }
        stage.isHidden = false
        stage.zPosition = lane.z - 0.002
        layer.bounds = CGRect(x: 0, y: 0, width: TeaTableInk.width * scale, height: TeaTableInk.height * scale)
        layer.position = CGPoint(x: mark.x - lane.approach*75*scale, y: height - mark.y)
        let progress = Double(tick-host.shift.start-660) / 480
        layer.removeAllAnimations()
        layer.opacity = Float(min(1, 10 * min(progress, 1-progress)))
        showing = host
        fading = moving
        guard moving else { return }
        let fade = CAKeyframeAnimation(keyPath: "opacity")
        fade.values = [0,1,1,0]
        fade.keyTimes = [0,0.1,0.9,1]
        fade.duration = 8
        fade.timeOffset = progress * fade.duration
        fade.beginTime = layer.convertTime(CACurrentMediaTime(), from: nil)
        fade.fillMode = .forwards
        fade.isRemovedOnCompletion = false
        layer.add(fade, forKey: "opacity")
    }
}
