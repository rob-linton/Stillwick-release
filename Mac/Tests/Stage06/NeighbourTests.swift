import AppKit

@main @MainActor
enum NeighbourTests {
    static let all = StreetPanel.allCases
    static let hour = NeighbourShift.duration
    static let half = NeighbourShift.midpoint

    static func main() async throws {
        appointments()
        try fishing()
        var samples = try jobs()
        ambience()
        let bundle = Bundle(path: CommandLine.arguments[1])!
        try await social(bundle)
        let resting = CastArt.prepared(bundle: bundle, state: VillageState(seed: 71, streets: []), panels: [])!
        var bytes = [NeighbourPage: Int]()
        let street: [NeighbourPage] = Neighbour.allCases.flatMap { [.road($0), .shop($0), .social($0)] }
        let books = street + [.river] + jobPages + (Invitation.guests + [.tea]).map(NeighbourPage.salon)
        let count = ["stand": 1, "turn": 12, "walk": 24, "pass": 24, "work": 48, "idle": 48,
                     "greet": 24, "cast": 48, "watch": 48, "haul": 48,
                     "prepare": 48, "action": 48, "finish": 48, "station": 2,
                     "wave": 36, "talk": 48, "offer": 24, "sit": 36, "sip": 48, "rise": 36, "listen": 36]
        for page in books {
            autoreleasepool {
                let book = SpriteBook(page.name, in: bundle, requiring: page.clips)!
                let sheet = book.sheet
                precondition(sheet.foot == 208 && sheet.height == 216 && sheet.pivot == 56)
                if case let .job(_, part) = page {
                    precondition(sheet.width == 176 && sheet.columns == (part == .station ? 2 : 8))
                    precondition(sheet.rows == (part == .station ? 1 : 6))
                    precondition(book.image.width == sheet.columns * 264 && book.image.height == sheet.rows * 324)
                    precondition(book.clips[part.rawValue]!.cells == Array(0..<(sheet.columns * sheet.rows)))
                } else {
                    precondition(sheet.width == 112)
                }
                for (clip, data) in book.clips {
                    let expected = clip == "watch" && page != .river ? 36 : count[clip]
                    precondition(data.cells.count == expected && data.fps == 24)
                }
                if page == .river {
                    tackle(book)
                    let grips = book.grips!
                    for cell in Set(book.clips.values.flatMap(\.cells)) {
                        precondition(grips.indices.contains(cell))
                        let grip = grips[cell]
                        precondition(abs(grip.x) <= book.sheet.width / 2 && (0...book.sheet.foot).contains(grip.y))
                        precondition(grip.angle.isFinite)
                    }
                }
                verifyHolds(page, book, resting)
                bytes[page] = book.image.bytesPerRow * book.image.height
            }
        }
        var maxBytes = 0
        var state = VillageState(seed: 71, streets: District(all))
        for _ in 0..<(24 * hour / 30) {
            let pages = NeighbourPlan.pages(state, visible: Set(all))
            maxBytes = max(maxBytes, pages.reduce(0) { $0 + bytes[$1]! })
            state.advance(30, streets: District(all))
        }
        print("New cast pages at half-second samples, peak", maxBytes, "decoded bytes")
        precondition(maxBytes < 180 * 1024 * 1024)
        samples.formUnion([330, half, hour + 610, hour + 790, hour + half, hour + half + 37,
                           2*hour+half, 3*hour+half, 6*hour+half, 13*hour+half, 18*hour])
        for tick in samples.sorted() {
            try await projection(bundle, tick)
        }
        print("Visible cast, interruption, unloaded artwork, night and prop checks passed")
    }

    static func appointments() {
        var actors = Set<Neighbour>(), days = 0, calls = 0
        for bits in 0...7 where bits != District.marketHidden.rawValue {
            let district = District(rawValue: bits)
            let panels = Set(district.visible.map(\.panel))
            var state = VillageState(seed: 71, streets: district)
            var played = Set<StreetPanel>()
            for _ in 0..<72 {
                let plan = NeighbourPlan(state)
                let visits = plan.bookings
                precondition(Set(visits.map(\.person)).count == visits.count)
                precondition(NeighbourPlan.pages(state, visible: []).isEmpty)
                for visit in visits {
                    actors.insert(visit.person)
                    let site = visit.site, lane = site.lane
                    played.insert(lane.panel)
                    precondition(panels.contains(lane.panel))
                    if let partner = visit.shift.partner {
                        let pair = visits.first { $0.person == partner }!
                        precondition(pair.site == site && pair.shift.partner == visit.person)
                        precondition(pair.keeper != visit.keeper)
                        if visit.keeper {
                            calls += 1
                            for offset in stride(from: 0, to: hour, by: 4) {
                                let tick = state.elapsed + offset
                                let a = visit.cue(at: tick), b = pair.cue(at: tick)
                                if b.clip == "outside" { continue }
                                let pa = a.frame(at: tick).foot, pb = b.frame(at: tick).foot
                                precondition((pa.x - pb.x)*lane.approach > min(pa.height, pb.height)*0.28,
                                             "Overlapping visitors on \(site) at \(tick)")
                            }
                        }
                    }
                    var cursor = state.elapsed
                    while cursor < visit.shift.end {
                        let cue = visit.cue(at: cursor)
                        precondition(cue.start == cursor && cue.end > cursor && cue.end <= visit.shift.end)
                        if cue.clip != "outside" {
                            precondition(cue.page.clips.contains(cue.clip))
                            let frame = cue.frame(at: cursor)
                            precondition(frame.foot.x.isFinite && frame.foot.height > 0)
                            let next = cue.frame(at: cue.end)
                            if cue.clip == "walk" { precondition(frame.index == 0 && next.index == 0) }
                            if cue.end < visit.shift.end {
                                let following = visit.cue(at: cue.end)
                                if following.clip != "outside" {
                                    let foot = following.frame(at: cue.end).foot
                                    precondition(abs(next.foot.x - foot.x) < 0.01 && abs(next.foot.y - foot.y) < 0.01)
                                }
                            }
                        }
                        cursor = cue.end
                    }
                }
                let original = state
                state.advance(half, streets: district)
                precondition(NeighbourPlan(state).bookings == visits)
                checkPrefetch(state, visible: panels)
                let partial = panels.subtracting([.market])
                checkPrefetch(state, visible: partial)
                precondition(original.neighbourhood.revision + 1 == state.neighbourhood.revision)
                state.advance(half, streets: district)
            }
            precondition(panels == played)
            days += 3
        }
        precondition(actors == Set(Neighbour.allCases))
        print(days, "layout-days,", calls, "paired visits on all seven nonempty street layouts")
    }

    static func ambience() {
        var previous = MarketAmbience.level(at: 0)
        for tick in stride(from: 0, through: 24 * hour, by: 30) {
            let gain = MarketAmbience.level(at: tick)
            precondition(gain > 0 && gain <= 0.421 && abs(gain-previous) < 0.005)
            previous = gain
        }
        precondition(previous == 0.42 && MarketAmbience.level(at: 18 * hour) < 0.05)
    }
}
