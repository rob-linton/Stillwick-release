import AppKit
import QuartzCore

/// One panel's projection of the village. It only owns layers, never time,
/// random choices, stock, a player or a display link.
@MainActor
final class VillageStage {
    private let panel: StreetPanel
    let images: CastArt
    private let places: PlaceStage
    private let postal: PostalStage
    private let passenger: PassengerStage
    private let homes: DomesticStage
    private let day: DayStage
    private let seasons: SeasonStage
    private let neighbours: NeighbourStage
    private let family: FamilyStage
    private let cart: CartStage
    private let courierPin = FamilyPin(), smithPin = FamilyPin()
    private var courier: Int?
    private let walker: ResidentLayer
    private let smith, cat: GestureLayer?
    private let visitor: SmithStage?
    private var activity: ActivitySpan?
    private var path: WalkingPath?
    private var first: Int?
    private var round = -1

    init(panel: StreetPanel, images: CastArt) {
        self.panel = panel
        self.images = images
        places = PlaceStage(panel: panel)
        postal = PostalStage(panel: panel)
        passenger = PassengerStage(panel: panel)
        homes = DomesticStage(panel: panel, bundle: images.bundle)
        day = DayStage(panel: panel)
        seasons = SeasonStage(panel: panel, bundle: images.bundle, prepared: images.takePlate(for: panel))
        neighbours = NeighbourStage(panel: panel, images: images)
        family = FamilyStage(panel: panel, images: images)
        cart = CartStage(panel: panel)
        walker = ResidentLayer(art: images.art, defaults: nil)
        walker.configure(for: panel)
        smith = panel == .market ? GestureLayer("Smith", images.smith, z: 0.5) : nil
        cat = panel == .market ? GestureLayer("Calico", images.cat, z: 2) : nil
        visitor = panel != .market ? SmithStage(panel: panel, images: images) : nil
    }

    var layers: [CALayer] {
        let players = [smith?.stage, walker.stage, cat?.stage, visitor?.stage].compactMap { $0 }
        let street = [seasons.painting] + places.layers + players + neighbours.layers
        return street + family.layers + cart.layers + [passenger.stage, postal.stage, seasons.air, day.stage, homes.stage]
    }

    func place(above video: CALayer) {
        guard let parent = video.superlayer else { return }
        let bounds = video.frame, size = walker.stage.bounds.size
        let scale = max(bounds.width/size.width, bounds.height/size.height)
        for layer in layers {
            if layer.superlayer !== parent { parent.addSublayer(layer) }
            layer.bounds = walker.stage.bounds
            layer.position = CGPoint(x: bounds.midX, y: bounds.midY)
            layer.setAffineTransform(CGAffineTransform(scaleX: scale, y: scale))
        }
    }

    /// Return the next change in ticks. All panels contribute to one alarm.
    func update(_ state: VillageState, moving: Bool) -> Int {
        let plan = state.schedule
        let span = plan.activity(at: state.phase)
        let local = state.phase - span.begin
        if activity != span || round != state.round {
            round = state.round
            activity = span
            path = WalkingPath(activity: span, panel: panel, route: images.art.route,
                               trip: images.journey(for: span.action))
            first = nil
        }
        let apprentice = state.onDuty(.apprentice)
        let run = apprentice == nil ? nil : path?.run(at: local)
        let next = run?.end ?? path?.runs.first(where: { $0.first > local })?.first ?? span.length
        seasons.update(state, moving: moving)
        day.update(state, moving: moving)
        passenger.update(state, moving: moving)
        places.update(state, moving: moving)
        postal.update(state, moving: moving)
        homes.update(state, moving: moving)
        var delay = min(next - local, neighbours.update(state, moving: moving))
        let sites = Set(neighbours.bookings.map(\.site))
        delay = min(delay, family.update(state, occupied: sites, moving: moving))
        delay = min(delay, cart.update(state, moving: moving, images: images))
        if !moving || first != (run?.first ?? -1) || courier != apprentice?.id {
            courier = apprentice?.id
            first = moving ? (run?.first ?? -1) : nil
            var torso = images.art.route.body
            if moving, let run {
                let key = MotionKey(action: span.action, panel: panel, first: run.first)
                let index = local - run.first
                let page = images.motion?.select(key, run: run)
                if images.motion != nil && page == nil {
                    walker.awaitDrawings(run, index: index, images: images)
                    first = nil
                } else {
                    walker.walk(run, index: index, images: images, page: page)
                    torso = page?[images.art.atlas]?.drawing ?? torso
                }
            } else {
                walker.stand(run, index: local - (run?.first ?? 0), resting: true, images: images)
            }
            if let chest = walker.sprites.first(where: { $0.pose == \.torso }) {
                courierPin.workshop(apprentice, on: chest.layer, book: torso, motion: "walk",
                                    moving: moving, smith: false)
            }
        }
        walker.stage.isHidden = panel != .market && run == nil
        if let visitor {
            return min(delay, visitor.update(state, moving: moving))
        }
        walker.tray.opacity = state.goods.stool == 0 ? 0 : 1
        if plan.take > state.phase { delay = min(delay, plan.take - state.phase) }
        // Keep just the current pose until a late page arrives. Do not
        // latch a new cycle until we can animate it from the current tick.
        func show(_ actor: GestureLayer, _ gesture: Gesture, at tick: Int, cycle: Int,
                  packed: Bool, select: () -> MotionAtlas.Sheet?) {
            let page = moving && packed ? select() : nil
            let waiting = moving && packed && page == nil
            actor.show(gesture, at: tick, cycle: cycle, moving: moving && !waiting, page: page)
            if waiting { RestingScene.hold([actor.sprite], images: images) }
        }
        let work = Workshop.action(state)
        let library = images.motion
        if let smith {
            let owner = state.onDuty(.smith)
            smith.stage.isHidden = owner == nil
            if owner != nil {
                show(smith, work, at: state.phase, cycle: state.round, packed: library?.packsSmith == true) {
                    library?.smith(.market(work, schedule: plan))
                }
            } else {
                smith.hide()
            }
            let atForge = !["depart", "vacant", "arrive"].contains(work.clip)
            smithPin.workshop(atForge ? owner : nil, on: smith.sprite, book: images.smith.sheet,
                              motion: "gesture", moving: false, smith: true)
        }
        let lap = state.elapsed / Calico.period, time = state.elapsed % Calico.period
        if let cat, let pose = Calico.actions(seed: state.seed, lap: lap).first(where: { $0.end > time }) {
            show(cat, pose, at: time, cycle: lap, packed: library?.packsCalico == true) {
                library?.calico(.page(for: pose))
            }
            delay = min(delay, pose.end - time)
        }
        return min(delay, work.end - state.phase)
    }
}
