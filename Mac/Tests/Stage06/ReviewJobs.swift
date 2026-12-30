import AppKit

extension NeighbourReview {
    /// Follow actual bookings and crop the moving street at native pixels.
    /// The default district here matches a laptop with an East display.
    static func shots(_ district: District) {
        var state = VillageState(seed: 71, streets: district)
        var seen = Set<Neighbour>()
        for _ in 0..<24 {
            for visit in NeighbourPlan(state).bookings where visit.job != nil {
                guard seen.insert(visit.person).inserted else { continue }
                var cue = visit.cue(at: state.elapsed)
                while cue.clip != "prepare" && cue.end < visit.shift.end { cue = visit.cue(at: cue.end) }
                precondition(cue.clip == "prepare")
                // Three seconds on either side show the walker passing
                // the equipment before turning, then stepping away again.
                let start = cue.start - 3*VillageClock.rate
                let lane = visit.site.lane, foot = visit.target
                let scale: CGFloat = lane.panel == .market ? 2 : 1
                let size = StreetJourney.size(for: lane.panel)
                let x = (foot.x - lane.approach*foot.height*0.19)*scale
                let y = (foot.y - foot.height*visit.scale*0.52)*scale
                let left = max(0, min(Int(size.width*scale)-960, Int(x)-480))
                let top = max(0, min(Int(size.height*scale)-540, Int(y)-270))
                print(visit.person.rawValue, lane.panel.rawValue, start, left/2*2, top/2*2,
                      MarketAmbience.level(at: start+6*VillageClock.rate))
            }
            state.advance(NeighbourShift.duration, streets: district)
        }
        precondition(seen.count == Neighbour.allCases.count-1)
    }
}
