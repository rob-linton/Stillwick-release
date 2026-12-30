import Foundation

extension NeighbourTests {
    static let equipped: Set<Neighbour> = [.baker, .fruit, .merchant, .post, .tea]
    private static let phases: [WorkRoutine.Part] = [.prepare, .action, .finish]
    private static let offsets: [Neighbour: Int] = [
        .baker: 0, .fruit: 0, .merchant: 56, .post: -147, .tea: -83, .child: 153, .elder: 90
    ]
    static var jobPages: [NeighbourPage] {
        offsets.keys.flatMap { person in
            (phases + (equipped.contains(person) ? [.station] : [])).map { .job(person, $0) }
        }
    }

    /// Sample the drawings a viewer could see, independently of the page
    /// loader's cue skipping. The 90th tick is included in the window.
    static func checkPrefetch(_ state: VillageState, visible: Set<StreetPanel>) {
        var expected = Set<NeighbourPage>()
        for visit in NeighbourPlan(state).bookings where visible.contains(visit.site.lane.panel) {
            for tick in state.elapsed...state.elapsed+90 {
                let cue = visit.cue(at: tick)
                if cue.clip != "outside" { expected.insert(cue.page) }
                if let station = cue.station { expected.insert(station) }
            }
        }
        let loaded = NeighbourPlan.pages(state, visible: visible)
        precondition(loaded.count == expected.count && Set(loaded) == expected)
    }

    /// Include a missed flour delivery so an unavailable job is tested too.
    /// Return sample times for exercising the actual layers on all three streets.
    static func jobs() throws -> Set<Int> {
        var samples = Set<Int>()
        for bits in 0...7 where bits != District.marketHidden.rawValue {
            let district = District(rawValue: bits)
            var state = VillageState(seed: 71, streets: district)
            var checked = Set<Neighbour>()
            var missed = false, home = false
            for _ in 0..<(7*24) {
                let visits = NeighbourPlan(state).bookings
                for visit in visits {
                    let person = visit.person
                    let order = state.neighbourhood.bookings.first { $0.call.traveller == person }
                    let expected: Bool
                    switch order?.call {
                    case .bake, .harvest, .work(.post), .work(.merchant), .work(.tea), .work(.child), .work(.elder):
                        expected = order?.waiting == false
                    default: expected = false
                    }
                    if !expected {
                        if order?.call == .bake && order?.waiting == true { missed = true }
                        if visit.shift.task == .home { home = true }
                        precondition(visit.job == nil)
                        continue
                    }
                    precondition(visit.job?.person == person && visit.fishing == nil)
                    precondition(visit.shift.partner == nil && visit.shift.task == .work && visit.site != .bridge)
                    checkCrop(visit)
                    if equipped.contains(person) { checkAisle(visit, center: state.elapsed + half + offsets[person]!) }
                    if !checked.insert(person).inserted { continue }
                    let center = state.elapsed + half + offsets[person]!
                    try checkJob(visit, in: state, center: center)
                    if district == District(all) {
                        samples.insert(center)
                        if person == .post {
                            let first = center-180, last = center+180
                            let arrival = visit.cue(at: first-55), departure = visit.cue(at: last+30)
                            samples.formUnion([arrival.start+15, first-1, first+35,
                                               last-1, last, departure.end-15])
                        }
                    }
                }
                state.advance(hour, streets: district)
            }
            precondition(missed && home && checked == Set(offsets.keys), "Incomplete jobs in layout \(bits)")
        }
        print("Seven jobs, work pitches, page boundaries and resumption passed on all street layouts")
        return samples
    }

    /// Sample both passes across the front of the desk, planter or oven.
    /// The sole must clear the base before the walker turns into the stall.
    private static func checkAisle(_ visit: NeighbourPlan.Booking, center: Int) {
        let stop = visit.target, height = stop.height * visit.scale
        for tick in [center-235, center+210] {
            let walk = visit.cue(at: tick)
            precondition(walk.clip == "walk")
            var crossed = false
            for time in walk.start..<walk.end {
                let foot = walk.frame(at: time).foot
                let distance = abs(foot.x-stop.x) / height
                if (0.21...0.58).contains(distance) {
                    precondition(foot.y > stop.y + height*0.06, "Walked through \(visit.site)")
                    crossed = true
                }
            }
            precondition(crossed)
        }
    }

    private static func checkJob(_ visit: NeighbourPlan.Booking, in initial: VillageState, center: Int) throws {
        let person = visit.person, panel = visit.site.lane.panel
        let station: NeighbourPage? = equipped.contains(person) ? .job(person, .station) : nil
        let first = center-180, last = center+180
        var frames = Set<Int>()
        for tick in first..<last {
            let cue = visit.cue(at: tick), index = (tick-first)/120
            precondition(cue.start == first + index*120 && cue.end == cue.start+120)
            precondition(cue.clip == phases[index].rawValue && cue.page == .job(person, phases[index]))
            precondition(cue.station == nil && cue.facing == -visit.site.lane.approach)
            let frame = cue.frame(at: tick)
            precondition(frame.foot.x == visit.target.x && frame.foot.y == visit.target.y)
            precondition(frame.index == (tick-cue.start)*24/60)
            frames.insert(index*48 + frame.index)
        }
        precondition(frames == Set(0..<144))
        for tick in [first-55, first-54, first-1, last, last+30] {
            let cue = visit.cue(at: tick)
            precondition(cue.page == .road(person) && cue.station == station)
            if tick == first-1 || tick == last {
                precondition(cue.clip == "stand" && cue.facing == -visit.site.lane.approach)
            }
        }
        for boundary in stride(from: first, through: last, by: 120) {
            for tick in [boundary-91, boundary-90, boundary] {
                var state = initial
                state.advance(tick-initial.elapsed, streets: initial.neighbourhood.district)
                checkPrefetch(state, visible: [panel])
                checkPrefetch(state, visible: Set(all).subtracting([panel]))
            }
        }
        // Recreate the presenter across settlement. Neither the work pitch
        // nor the current pose may depend on stock after the transfer.
        var uninterrupted = initial
        let district = initial.neighbourhood.district
        uninterrupted.advance(hour-1, streets: district)
        for offset in [half-1, half, half+1] {
            var state = initial
            state.advance(offset, streets: district)
            let data = try JSONEncoder().encode(state)
            var resumed = try JSONDecoder().decode(VillageState.self, from: data)
            precondition(resumed.valid && resumed == state)
            let restored = NeighbourPlan(resumed).bookings.first { $0.person == person }!
            precondition(restored == visit && restored.cue(at: resumed.elapsed) == visit.cue(at: resumed.elapsed))
            resumed.advance(hour-1-offset, streets: district)
            precondition(resumed == uninterrupted)
        }
    }

    /// Keep the complete job cel in the visible painting, including the
    /// asymmetric space beyond the hands when a worker faces left.
    private static func checkCrop(_ visit: NeighbourPlan.Booking) {
        let lane = visit.site.lane, mark = visit.target
        let grid = StreetJourney.size(for: lane.panel)
        let scale = mark.height * visit.scale / 200
        let cell = CGRect(x: mark.x - (lane.approach > 0 ? 120 : 56)*scale,
                          y: grid.height-mark.y-8*scale, width: 176*scale, height: 216*scale)
        for size in [CGSize(width: 1728, height: 1117), CGSize(width: 3440, height: 1440)] {
            let display = CGRect(origin: .zero, size: size)
            let rect = StreetViewport.rect(lane.panel, in: display)
            let zoom = max(rect.width/grid.width, rect.height/grid.height)
            let drawn = CGRect(x: rect.midX + (cell.minX-grid.width/2)*zoom,
                               y: rect.midY + (cell.minY-grid.height/2)*zoom,
                               width: cell.width*zoom, height: cell.height*zoom)
            precondition(display.contains(drawn), "Cropped \(visit.person) at \(visit.site) in \(size)")
        }
    }
}
