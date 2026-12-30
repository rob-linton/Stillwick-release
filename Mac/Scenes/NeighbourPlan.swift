import CoreGraphics

/// Occupancy is decided once per village hour, independently of which
/// renderer happens to request the drawing. A caller travels with their host.
struct NeighbourPlan {
    struct Booking: Equatable {
        let person: Neighbour
        let shift: NeighbourShift
        let site: NeighbourSite
        var keeper: Bool {
            shift.partner != nil ? shift.host : shift.task == .work
        }
    }
    let bookings: [Booking]

    init(_ state: VillageState) {
        let streets = state.neighbourhood.district.visible.map(\.panel)
        var available = NeighbourSite.allCases.filter { streets.contains($0.lane.panel) }
        var result = [Booking]()
        var occupied = Set<StreetPanel>()
        for paired in [true, false] {
            for person in Neighbour.allCases {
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
                result.append(Booking(person: person, shift: shift, site: site))
                if let guest = shift.partner, let visit = state.shift(guest) {
                    result.append(Booking(person: guest, shift: visit, site: site))
                }
            }
        }
        bookings = result
    }

    /// One road or counter page per visible person. The next hour's
    /// opening poses may be decoded during the last second of this one.
    static func pages(_ state: VillageState, visible: Set<StreetPanel>) -> [NeighbourPage] {
        func active(_ snapshot: VillageState) -> [NeighbourPage] {
            var result: [NeighbourPage] = []
            for visit in NeighbourPlan(snapshot).bookings where visible.contains(visit.site.lane.panel) {
                var cursor = snapshot.elapsed
                while cursor < visit.shift.end && cursor <= snapshot.elapsed + 90 {
                    let cue = visit.cue(at: cursor)
                    if cue.clip != "outside", !result.contains(cue.page) { result.append(cue.page) }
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

struct NeighbourPage: Hashable {
    let person: Neighbour
    let shop: Bool
    var name: String { "Neighbour-" + person.rawValue + (shop ? "-shop" : "-road") }
    var clips: Set<String> {
        shop ? ["work", "idle", "greet", "stand", "pass"] : ["walk", "turn", "greet", "stand", "pass"]
    }
}
