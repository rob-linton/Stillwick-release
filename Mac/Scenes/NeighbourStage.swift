import QuartzCore

/// Visible appointments only. The village decides who is present, this
/// view owns the drawing layers and contributes deadlines to the one alarm.
@MainActor
final class NeighbourStage {
    private let panel: StreetPanel
    private let images: CastArt
    private let actors: [(Neighbour, NeighbourActor)]
    private let counters: [TradeCounter]
    private let table = TeaTable()
    private(set) var bookings = [NeighbourPlan.Booking]()
    private var hour: Int?
    private var district: District?

    init(panel: StreetPanel, images: CastArt) {
        self.panel = panel
        self.images = images
        let size = StreetJourney.size(for: panel)
        actors = Neighbour.allCases.map { ($0, NeighbourActor($0, size: size)) }
        counters = (NeighbourSite.counters + [.square]).filter { $0.lane.panel == panel }.map { TradeCounter(site: $0) }
    }

    var layers: [CALayer] {
        actors.map { $0.1.stage } + actors.compactMap { $0.1.fishing?.stage ?? $0.1.station?.stage }
            + counters.map(\.stage) + [table.stage]
    }

    func update(_ state: VillageState, moving: Bool) -> Int {
        let tick = state.elapsed
        var delay = NeighbourShift.duration - tick % NeighbourShift.duration
        guard images.motion != nil else { return delay }
        let shift = tick / NeighbourShift.duration
        if shift != hour || district != state.neighbourhood.district {
            hour = shift
            district = state.neighbourhood.district
            bookings = NeighbourPlan(state).bookings.filter { $0.site.lane.panel == panel }
        }
        var present = Set<Neighbour>(), passing = Set<Neighbour>()
        for (person, actor) in actors {
            guard let visit = bookings.first(where: { $0.person == person }) else {
                actor.hide()
                continue
            }
            let cue = visit.cue(at: tick)
            actor.show(cue, at: tick, moving: moving, images: images)
            if actor.present { present.insert(person) }
            if actor.passing || (!moving && actor.present && (cue.clip == "pass" || cue.clip == "offer")) {
                passing.insert(person)
            }
            delay = min(delay, cue.end - tick)
        }
        let host = bookings.first { $0.meeting == .supper && $0.keeper && present.contains($0.person)
            && $0.shift.partner.map(present.contains) == true }
        table.update(host, at: tick, moving: moving)
        for counter in counters {
            let keeper = bookings.first { $0.site == counter.site && $0.keeper && present.contains($0.person) }
            let ready = keeper.map { passing.contains($0.person) && $0.shift.partner.map(passing.contains) == true } ?? false
            delay = min(delay, counter.update(keeper, state: state, moving: moving, ready: ready))
        }
        return delay
    }
}
