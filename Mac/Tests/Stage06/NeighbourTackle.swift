import CoreGraphics

extension NeighbourTests {
    /// Sample from the saved clock alone. Verify the water contact stays
    /// within the painted river and the fish appears only on settlement.
    static func tackle(_ book: SpriteBook) {
        let grips = book.grips!
        precondition(!FishingGrip.valid(Array(grips.prefix(1)), clips: book.clips))
        for panel in all {
            let district = District([panel])
            let water: CGRect
            switch panel {
            case .market: water = CGRect(x: 979, y: 751, width: 142, height: 66)
            case .east: water = CGRect(x: 1900, y: 1110, width: 232, height: 105)
            case .west: water = CGRect(x: 2480, y: 1090, width: 266, height: 112)
            }
            for hourIndex in [1, 6, 23] {
                var state = VillageState(seed: 71, streets: district)
                state.advance(hourIndex * hour, streets: district)
                let visit = NeighbourPlan(state).bookings.first { $0.fishing != nil }!
                let start = visit.shift.start
                let bank = visit.target, scale = bank.height * visit.scale / 200
                var caught = false
                func frame(_ cue: NeighbourCue, at tick: Int) -> FishingLine {
                    let cells = book.clips[cue.clip]!.cells
                    let grip = FishingGrip.sample(cue, at: tick, cells: cells, grips: grips)
                    return FishingLine(cue, tick: tick, grip: grip)
                }
                for tick in start..<visit.shift.end {
                    let cue = visit.cue(at: tick)
                    guard cue.page == .river else { continue }
                    let line = frame(cue, at: tick)
                    if line.fishAlpha > 0 {
                        precondition(tick >= start+half && cue.clip == "haul" && visit.fishing == .landing)
                        caught = true
                    }
                    if line.wake > 0 || line.ring > 0 && line.ring < 1 {
                        let point = CGPoint(x: bank.x + scale * line.water.x, y: bank.y - scale * line.water.y)
                        precondition(water.contains(point))
                    }
                    if tick+1 == cue.end {
                        let next = visit.cue(at: tick+1)
                        if next.page == .river {
                            let a = frame(cue, at: tick+1), b = frame(next, at: tick+1)
                            // The last held breathing cel is two drawings
                            // shy of the start of the next loop.
                            let step = hypot(a.tip.x - b.tip.x, a.tip.y - b.tip.y) * scale
                            precondition(step < 0.2 && a.eye == b.eye && a.ring == b.ring)
                        }
                    }
                }
                precondition(caught == (hourIndex != 23))
            }
        }
        print("Bank positions, continuous line, catch and empty hook passed")
    }
}
