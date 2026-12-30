import QuartzCore

/// One optional job for the whole village. The owner assigns the worker,
/// the route is repeatable, and the actor never adjusts the stock.
@MainActor
final class ProductionStage {
    private let panel: StreetPanel
    private let actor: StreetFigure
    let bed: SeedBed
    private var route: ProductionRoute?
    private var current: FamilyCue?
    var stage: CALayer { actor.stage }

    init(panel: StreetPanel) {
        self.panel = panel
        bed = SeedBed(panel)
        actor = StreetFigure("Stillwick.Production", size: StreetJourney.size(for: panel))
    }

    func update(_ state: VillageState, avoiding bookings: [NeighbourPlan.Booking],
                images: CastArt, moving: Bool) -> Int {
        let tick = state.elapsed
        guard let job = state.neighbourhood.production, job.street.panel == panel,
              (0..<NeighbourShift.duration).contains(tick-job.start),
              let worker = state.lineage.person(job.worker) else {
            actor.hide()
            bed.clear()
            current = nil
            route = nil
            return NeighbourShift.duration - tick % NeighbourShift.duration
        }
        if job != route?.job {
            actor.hide()
            current = nil
            route = ProductionRoute(job, avoiding: Set(bookings.map(\.site)),
                                    family: state.familyScene.contains { $0.panel == panel })
        }
        guard let route else { return NeighbourShift.duration }
        bed.show(route, at: tick, moving: moving)
        let cue = route.cue(at: tick)
        guard cue.clip != "outside" else {
            actor.hide()
            current = nil
            return cue.end - tick
        }
        if moving && current == cue { return cue.end - tick }
        guard let book = actor.last ?? images.motion?.costume(job.page) else { return cue.end - tick }
        current = moving ? cue : nil
        stage.zPosition = route.lane.z
        actor.show(book, named: job.page.name, clip: cue.clip,
                   timing: cue.start..<cue.end, at: tick, moving: moving,
                   images: images, lane: route.lane, facing: route.lane.approach * (cue.returning ? -1 : 1),
                   ribbon: worker.accent, frame: { route.frame(cue, at: $0) })
        return cue.end - tick
    }
}
