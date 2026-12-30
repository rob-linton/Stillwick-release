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
        var meeting: SocialMeeting?
        var ribbon: Int?
        var growth: CGFloat?
        var pipAtOven = false
        var keeper: Bool {
            if meeting == .pupil { return false }
            return shift.partner != nil ? shift.host : shift.task == .work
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
                if person == .child, state.neighbourhood.bookings.contains(where: { $0.call == .watchOven }) {
                    if let oven = result.first(where: { $0.person == .baker && $0.job != nil }) {
                        result.append(Booking(person: person, shift: shift, site: oven.site, meeting: .pupil))
                    }
                    continue
                }
                let meeting = SocialMeeting.encounter(person, shift: shift)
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
                let pitch: NeighbourSite = (job != nil || meeting != nil) && site == .bridge ? .square : site
                result.append(Booking(person: person, shift: shift, site: pitch, job: job, meeting: meeting))
                if let guest = shift.partner, let visit = state.shift(guest) {
                    result.append(Booking(person: guest, shift: visit, site: pitch, meeting: meeting))
                }
            }
        }
        let family = state.familyScene.flatMap(\.people)
        bookings = result.compactMap { visit in
            guard let actor = state.lineage.holder(visit.person.role),
                  !family.contains(where: { $0.id == actor.id }) else { return nil }
            var cast = visit
            cast.ribbon = actor.accent
            cast.pipAtOven = visit.person == .baker && actor.id == 7
            if visit.person == .child {
                cast.growth = FamilyPage.scale(actor, on: state.lineage.day)
            }
            return cast
        }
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
                    if cue.clip != "outside", !result.contains(cue.drawing) { result.append(cue.drawing) }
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
    indirect case successor(NeighbourPage)
    case road(Neighbour), shop(Neighbour), river
    case job(Neighbour, WorkRoutine.Part)
    case social(Neighbour), salon(Neighbour)
    var person: Neighbour {
        switch self {
        case let .successor(base): return base.person
        case let .road(person), let .shop(person), let .job(person, _): return person
        case let .social(person), let .salon(person): return person
        case .river: return .fisher
        }
    }
    var name: String {
        let prefix = "Neighbour-" + person.rawValue
        switch self {
        case let .successor(base): return base.name.replacingOccurrences(of: "Neighbour-", with: "Successor-")
        case .shop: return prefix + "-shop"
        case .road: return prefix + "-road"
        case .river: return prefix + "-river"
        case .social: return prefix + "-social"
        case .salon: return prefix + "-salon"
        case let .job(_, part): return prefix + "-" + part.rawValue
        }
    }
    var clips: Set<String> {
        switch self {
        case let .successor(base): return base.clips
        case .shop: return ["work", "idle", "greet", "stand", "pass"]
        case .road: return ["walk", "turn", "greet", "stand", "pass"]
        case .river: return ["cast", "watch", "haul"]
        case .social: return ["watch", "talk", "wave", "offer"]
        case .salon: return ["sit", "sip", "listen", "rise"]
        case let .job(_, part): return [part.rawValue]
        }
    }
}
