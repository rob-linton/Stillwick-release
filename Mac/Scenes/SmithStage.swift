import AppKit
import QuartzCore

extension SmithWalk {
    struct Sample {
        let x, y, scale, facing: CGFloat
        let depth: StreetDepth
        let gesture: Gesture
    }

    static func sample(on panel: StreetPanel, tick: Int) -> Sample? {
        let path = waypoints(on: panel)
        let t = Double(tick) / Double(VillageClock.rate)
        guard let index = path.lastIndex(where: { $0.time <= t }), index + 1 < path.count,
              path[index].visible else { return nil }
        let a = path[index], b = path[index+1]
        let u = CGFloat((t-a.time)/(b.time-a.time))
        let name = a.walking ? "walk" : a.turning ? "turn" : "stand"
        // Preserve the phase of the stride through the control points.
        let origin = a.walking ? path[...index].last(where: { $0.turning })?.time ?? -0.5 : a.time
        let start = a.walking ? origin + 0.5 : origin
        let gesture = Gesture(clip: name, start: Int(start * 60), length: Int((b.time - start) * 60),
                              x: a.x + u * (b.x-a.x), facing: a.facing)
        return Sample(x: gesture.x, y: a.y + u * (b.y-a.y), scale: (a.height + u * (b.height-a.height)) / 205,
                      facing: a.facing, depth: a.depth, gesture: gesture)
    }
}

/// A single animation for the walk out, pause, turn and return.
@MainActor
final class SmithStage {
    let stage = CALayer()
    private let drawing = CALayer()
    private let panel: StreetPanel
    private let images: CastArt
    private var round: Int?
    private let pin = FamilyPin()

    init(panel: StreetPanel, images: CastArt) {
        self.panel = panel
        self.images = images
        stage.name = "Stillwick.SmithVisit"
        stage.zPosition = 2
        stage.isHidden = true
        drawing.anchorPoint = images.smith.sheet.anchor
        stage.addSublayer(drawing)
    }

    func update(_ state: VillageState, moving: Bool) -> Int {
        let plan = state.schedule, away = plan.smithAway
        guard state.job.smith.panel == panel, away.contains(state.phase), let owner = state.onDuty(.smith) else {
            pin.clear()
            stage.isHidden = true
            drawing.contents = nil
            drawing.removeAllAnimations()
            stage.mask = nil
            round = nil
            return state.phase < away.lowerBound ? away.lowerBound - state.phase : plan.end - state.phase
        }
        let remaining = away.upperBound - state.phase
        if moving, state.round == round { return remaining }
        let elapsed = state.phase - away.lowerBound
        guard let pose = SmithWalk.sample(on: panel, tick: elapsed) else { return remaining }
        let compact = moving && images.motion?.packsSmith == true
        let page = compact ? images.motion?.smith(.visit) : nil
        let waiting = compact && page == nil
        round = moving && !waiting ? state.round : nil
        let mask = CALayer()
        mask.frame = stage.bounds
        mask.contents = images.mask(.route(pose.depth))
        stage.mask = mask
        stage.isHidden = false
        drawing.removeAllAnimations()
        let book = images.smith
        func position(_ p: SmithWalk.Sample) -> CGPoint { CGPoint(x: p.x, y: stage.bounds.height - p.y) }
        func rect(_ p: SmithWalk.Sample, _ tick: Int) -> CGRect {
            let id = book.sample(p.gesture, at: tick).cell
            return page?.rects[id] ?? book.sheet.rect(id)
        }
        drawing.contents = page?.image ?? book.image
        drawing.position = position(pose)
        drawing.bounds = book.sheet.bounds(size: 160 * pose.scale)
        drawing.contentsRect = rect(pose, elapsed)
        drawing.transform = CATransform3DMakeScale(pose.facing, 1, 1)
        if waiting { RestingScene.hold([drawing], images: images) }
        defer { pin.workshop(owner, on: drawing, book: book.sheet, motion: "visit", moving: moving, smith: true) }
        guard moving && !waiting else { return remaining }

        let duration = Double(away.count)/60
        var positions = [NSValue](), sizes = [NSValue](), cells = [NSValue](), faces = [NSValue]()
        for i in 0..<Int(24 * duration) {
            let tick = (i * 60 + 12) / 24
            guard let p = SmithWalk.sample(on: panel, tick: tick) else { continue }
            positions.append(NSValue(point: position(p)))
            sizes.append(NSValue(rect: book.sheet.bounds(size: 160 * p.scale)))
            cells.append(NSValue(rect: rect(p, tick)))
            faces.append(NSValue(caTransform3D: CATransform3DMakeScale(p.facing, 1, 1)))
        }
        func keys(_ key: String, _ values: [NSValue], discrete: Bool = false) -> CAAnimation {
            let animation = CAKeyframeAnimation(keyPath: key)
            animation.duration = duration
            animation.values = discrete ? values : values + values.suffix(1)
            animation.calculationMode = discrete ? .discrete : .linear
            return animation
        }
        let group = CAAnimationGroup()
        group.duration = duration
        group.timeOffset = Double(elapsed)/60
        group.beginTime = stage.convertTime(CACurrentMediaTime(), from: nil)
        group.animations = [keys("position", positions), keys("bounds", sizes),
                            keys("contentsRect", cells, discrete: true), keys("transform", faces, discrete: true)]
        group.preferredFrameRateRange = CAFrameRateRange(minimum: 12, maximum: 60, preferred: 24)
        group.fillMode = .forwards
        group.isRemovedOnCompletion = false
        drawing.add(group, forKey: "visit")
        return remaining
    }
}
