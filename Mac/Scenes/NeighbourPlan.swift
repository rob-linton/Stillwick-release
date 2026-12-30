import CoreGraphics

/// Occupancy is decided once per village hour, independently of which
/// renderer happens to request the drawing. A caller travels with their host.
struct NeighbourPlan {
    struct Booking: Equatable {
        let person: Neighbour
        let shift: NeighbourShift
        let site: NeighbourSite
        var fishing: FishingTrip?
        var job: WorkRoutine?
        var keeper: Bool {
            shift.partner != nil ? shift.host : shift.task == .work
        }
    }
    let bookings: [Booking]

    init(_ state: VillageState) {
        let streets = state.neighbourhood.district.visible.map(\.panel)
        var available = NeighbourSite.counters.filter { streets.contains($0.lane.panel) }
        var result = [Booking]()
        var occupied = Set<StreetPanel>()
        // The bank is the only pitch that cannot move into a spare shop.
        let angler = FishingTrip.reserve(in: state, streets: streets)
        if let angler {
            result.append(angler)
            occupied.insert(angler.site.lane.panel)
            available.removeAll { $0 == angler.site }
        }
        for paired in [true, false] {
            for person in Neighbour.allCases {
                if person == angler?.person { continue }
                guard let shift = state.shift(person), (shift.partner != nil) == paired,
                      !paired || shift.host else { continue }
                let order = NeighbourSite.choices(for: person)
                let choices = (order + available).filter { available.contains($0) }
                guard let site = choices.first(where: { !occupied.contains($0.lane.panel) }) ?? choices.first
                else { continue } // The remaining solo jobs stay indoors.
                occupied.insert(site.lane.panel)
                available.removeAll {
                    $0 == site || (site == .postOffice && $0 == .clock) || (site == .clock && $0 == .postOffice)
                }
                let job = paired ? nil : WorkRoutine(person, in: state)
                // The bridge shares a slot with the work pitch below it.
                // A press or oven must stand on paving clear of the rails.
                let pitch: NeighbourSite = job != nil && site == .bridge ? .square : site
                result.append(Booking(person: person, shift: shift, site: pitch, job: job))
                if let guest = shift.partner, let visit = state.shift(guest) {
                    result.append(Booking(person: guest, shift: visit, site: site))
                }
            }
        }
        bookings = result
    }

    /// Only the visible actors' upcoming poses and equipment. The next
    /// hour's opening poses can load during the last second of this one.
    static func pages(_ state: VillageState, visible: Set<StreetPanel>) -> [NeighbourPage] {
        func active(_ snapshot: VillageState) -> [NeighbourPage] {
            var result: [NeighbourPage] = []
            for visit in NeighbourPlan(snapshot).bookings where visible.contains(visit.site.lane.panel) {
                var cursor = snapshot.elapsed
                while cursor < visit.shift.end && cursor <= snapshot.elapsed + 90 {
                    let cue = visit.cue(at: cursor)
                    if cue.clip != "outside", !result.contains(cue.page) { result.append(cue.page) }
                    if let station = cue.station, !result.contains(station) { result.append(station) }
                    cursor = cue.end
                }
            }
            return result
        }
        var pages = active(state)
        let left = NeighbourShift.duration - state.elapsed % NeighbourShift.duration
        if left <= VillageClock.rate {
            var next = state
            next.advance(left, streets: District(Array(visible)))
            for page in active(next) where !pages.contains(page) { pages.append(page) }
        }
        return pages
    }
}

enum NeighbourPage: Hashable {
    case road(Neighbour), shop(Neighbour), river
    case job(Neighbour, WorkRoutine.Part)
    var person: Neighbour {
        switch self {
        case let .road(person), let .shop(person), let .job(person, _): return person
        case .river: return .fisher
        }
    }
    var name: String {
        let prefix = "Neighbour-" + person.rawValue
        switch self {
        case .shop: return prefix + "-shop"
        case .road: return prefix + "-road"
        case .river: return prefix + "-river"
        case let .job(_, part): return prefix + "-" + part.rawValue
        }
    }
    var clips: Set<String> {
        switch self {
        case .shop: return ["work", "idle", "greet", "stand", "pass"]
        case .road: return ["walk", "turn", "greet", "stand", "pass"]
        case .river: return ["cast", "watch", "haul"]
        case let .job(_, part): return [part.rawValue]
        }
    }
}
