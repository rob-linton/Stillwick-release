import AppKit

/// A projection of the recorded route. All panels derive a single crossing
/// from the same departure. Empty hours hold no drawings or animation keys.
@MainActor
final class PostalStage {
    let stage = CALayer()
    private let panel: StreetPanel
    private var booking: Booking?
    private var motion: PostalMotion?
    private var last: Int?

    private enum Booking: Equatable {
        case route(PostalPath)
        case sight(PostalSight, Int, CGRect)
    }

    init(panel: StreetPanel) {
        self.panel = panel
        stage.name = "Stillwick.AirMail"
        stage.bounds = CGRect(origin: .zero,size: StreetJourney.size(for:panel))
        stage.zPosition = 0.36
        stage.isHidden = true
    }

    private var window: CGRect {
        guard let parent = stage.superlayer else { return stage.bounds }
        let rect = stage.convert(parent.bounds,from:parent).intersection(stage.bounds)
        return rect.isEmpty ? stage.bounds : rect
    }

    func update(_ state: VillageState, moving: Bool) {
        if let bag = state.post.flight {
            let path = PostalPath(bag,on:panel,window:window)
            show(path.map(Booking.route),tick:state.elapsed-bag.start,moving:moving)
        } else if let sight = PostalSight(state,panel:panel) {
            show(.sight(sight,state.date.day,window),tick:state.elapsed % NeighbourShift.duration,moving:moving)
        } else if booking != nil { show(nil,tick:0,moving:false) }
    }

    private func show(_ next: Booking?, tick: Int, moving: Bool) {
        if next == booking && moving, let last, (0...2*VillageClock.rate).contains(tick-last) {
            self.last = tick
            return
        }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }
        if booking != next {
            motion?.root.removeFromSuperlayer()
            motion = nil
            last = nil
            booking = next
            stage.isHidden = next == nil
            guard let next else { return }
            let rig = PostalMotion()
            switch next {
            case let .route(path):
                stage.zPosition = 0.36
                rig.crossing(path)
            case let .sight(sight,day,frame):
                // Let the river lights shine through the dusk wash.
                stage.zPosition = sight == .shoal ? 20.25 : 0.36
                rig.wonder(sight,on:panel,day:day,window:frame)
            }
            stage.addSublayer(rig.root)
            motion = rig
        }
        motion?.join(tick:tick,moving:moving)
        last = moving ? tick : nil
    }
}
