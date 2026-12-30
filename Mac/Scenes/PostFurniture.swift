import AppKit

/// Furniture appears at the arrival cue and leaves at the turn. The
/// small moving parts share that cue's time base and need no deadlines.
@MainActor final class PostFurniture {
    let stage = CALayer()
    private var playing = false

    init() {
        stage.name = "Stillwick.PostFurniture"
        stage.isHidden = true
    }

    func clear() {
        playing = false
        stage.isHidden = true
        stage.removeAllAnimations()
        stage.sublayers?.forEach {
            $0.removeAllAnimations()
            $0.contents = nil
            $0.removeFromSuperlayer()
        }
    }

    func show(_ action: PostAction, _ march: FamilyMarch, at tick: Int, moving: Bool) {
        guard [.post, .sort, .write, .reply, .shop, .feed, .garden].contains(action) else { return }
        let offset = tick - march.scene.start - 620
        guard (0..<560).contains(offset) else {
            if !stage.isHidden { clear() }
            return
        }
        if playing && moving { return }
        clear()
        playing = moving
        stage.isHidden = false
        stage.zPosition = march.lane.z - 0.015
        let mark = march.tracks[0].stop
        let unit = mark.height / 200, sign = march.lane.approach
        let floor = CGPoint(x: mark.x, y: StreetJourney.size(for: march.scene.panel).height - mark.y)
        let motion = PostMotion(stage: stage, foot: floor, sign: sign, unit: unit, tick: offset, moving: moving)
        motion.fade()
        if action == .feed {
            motion.feed(march.scene.panel)
            return
        }
        let size = CGSize(width: 146, height: 178)
        motion.put(size, x: 73, y: 89) { pen in
            pen.c.translateBy(x: -73, y: 0)
            switch action {
            case .post: pen.letterBox()
            case .shop: pen.shopClock()
            case .write, .reply, .sort: pen.desk(action)
            case .garden: pen.pot()
            default: break
            }
        }
        if action == .post { motion.raiseFlag() }
        if action == .shop { motion.pendulum() }
    }
}
