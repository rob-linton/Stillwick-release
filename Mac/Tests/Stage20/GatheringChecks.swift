import AppKit

@MainActor enum GatheringChecks {
    /// Geometry also covers sites, ages and disagreement that might not be
    /// present on the three streets of one particular run.
    static func coverage() {
        let line = Lineage(seed: 71)
        let people = [LifeTrade.elder, .fisher, .carpenter].map { line.holder($0)! }
        var pictures = Set<Data>()
        for kind in PlaceKind.allCases {
            let roll = GatheringPlan.sheet(kind)!
            precondition(pictures.insert(roll.dataProvider!.data! as Data).inserted)
            for street in Visit.allCases {
                for count in 2...3 {
                    let group = Array(people.prefix(count))
                    let call = CollectiveCall(id: 1, kind: kind, street: street, start: 1800,
                                              cast: group.map(\.id), dissenters: [group.last!.id])
                    let scene = FamilyAppearance(panel: street.panel, start: 1800, end: 3600,
                                                 occasion: .visit, people: group, gathering: call)
                    geometry(scene, day: line.day)
                    if kind == .library && street != .east {
                        let site: NeighbourSite = street == .market ? .fruitCart : .postOffice
                        let shift = NeighbourShift(start: scene.start, task: .deliver,
                                                   partner: street == .market ? .fruit : .post, friendly: true, host: false)
                        let baker = NeighbourPlan.Booking(person: .baker, shift: shift, site: site)
                        geometry(scene, day: line.day, occupied: [site], lunch: [site.lane.counter, baker.target])
                    }
                }
            }
        }
        let folded = GatheringPlan.cell(at: 660), open = GatheringPlan.cell(at: 900)
        precondition(folded != open && folded == GatheringPlan.cell(at: 1010))
        precondition(GatheringPlan.cell(at: 899) == open && GatheringPlan.cell(at: 901) == open)
    }

    static func geometry(_ scene: FamilyAppearance, day: Int, occupied: Set<NeighbourSite> = [],
                         lunch: [Pavement] = []) {
        let path = FamilyMarch(scene, day: day, avoiding: occupied)
        let ground = path.lane.counter, size = StreetJourney.size(for: scene.panel)
        let half = scene.start + NeighbourShift.midpoint
        for track in path.tracks {
            // Both readers and the onlooker need room beside the noon loaf.
            for target in lunch {
                let h = min(track.stop.height, target.height)
                precondition(abs(track.stop.x - target.x) > 0.4 * h || abs(track.stop.y - target.y) > h)
            }
            var tick = scene.start, walks = 0
            while tick < scene.end {
                let cue = path.cue(track, at: tick)
                precondition(cue.start == tick && cue.end > tick && cue.end <= scene.end)
                precondition(path.cue(track, at: cue.end - 1) == cue)
                if cue.clip == "walk" {
                    walks += 1
                    precondition(cue.end - tick == path.travel && track.steps > 0)
                }
                tick = cue.end
            }
            precondition(walks == 2 && track.stop.y < size.height && track.stop.x < size.width)
            let passing = path.cue(track, at: half)
            if track.index < 2 {
                precondition(passing.sharePlan && passing.frame(track, at: half).index == 12)
                let sign = path.lane.approach * (passing.returning ? -1 : 1)
                let x = track.stop.x + sign * track.stop.height * 44 / 200
                let y = track.stop.y - track.stop.height * 102 / 200
                precondition(abs(x - ground.x) < 0.01 && abs(y - ground.y + ground.height * 102 / 200) < 0.01)
            } else {
                precondition(passing.clip == "teach" || passing.clip == "wave")
            }
        }
        // Check both journeys, including perspective and staggered starts.
        for tick in stride(from: scene.start, to: scene.end, by: 3) {
            let points = path.tracks.compactMap { track -> CGFloat? in
                let cue = path.cue(track, at: tick)
                return cue.clip == "outside" ? nil : cue.frame(track, at: tick).foot.x
            }
            for (a, b) in zip(points, points.dropFirst()) {
                precondition((a - b) * path.lane.approach > 0, "Crossed feet")
            }
        }
    }

    static func handoff(_ opening: VillageState, streets: District, bundle: Bundle) throws {
        let call = opening.collective.call!
        let scene = opening.familyScene.first!
        precondition(scene.gathering == call && scene.people.map(\.id) == call.cast)
        precondition(opening.valid && opening.post.call == nil && opening.places.call == nil)
        let bookings = NeighbourPlan(opening).bookings
        let occupied = Set(bookings.map(\.site))
        let otherActors = bookings.compactMap { opening.lineage.holder($0.person.role)?.id }
        precondition(Set(call.cast).isDisjoint(with: otherActors))
        if let shift = opening.neighbourhood.production { precondition(!call.cast.contains(shift.worker)) }
        geometry(scene, day: opening.lineage.day, occupied: occupied)
        var state = opening
        state.advance(899, streets: streets)
        let art = CastArt.prepared(bundle: bundle, state: state, panels: [scene.panel])!
        let family = FamilyStage(panel: scene.panel, images: art)
        func sample(_ state: VillageState, holder: Int, moving: Bool) -> CGPoint {
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            defer { CATransaction.commit() }
            let delay = family.update(state, occupied: occupied, moving: moving)
            if state.elapsed == scene.start + 899 { precondition(delay == 1) }
            let layers = family.layers.flatMap { $0.sublayers ?? [] }
            let sheets = layers.filter { $0.name == "Stillwick.SitePlan" }
            precondition(sheets.count == 1)
            let plan = sheets[0]
            precondition(plan.superlayer === family.layers[holder])
            precondition(plan.contentsRect == GatheringPlan.cell(at: 900))
            if moving {
                let roll = plan.animation(forKey: "contentsRect")!
                precondition(roll.duration < 3 && roll.repeatCount == 0)
            } else {
                precondition(layers.allSatisfy { $0.animationKeys() == nil })
                precondition(plan.superlayer!.mask!.frame.contains(plan.frame))
            }
            return plan.position
        }
        let first = sample(state, holder: 0, moving: true)
        let bytes = try JSONEncoder().encode(state)
        var resumed = try JSONDecoder().decode(VillageState.self, from: bytes)
        precondition(resumed.valid && resumed.familyScene == [scene])
        resumed.advance(1, streets: streets)
        precondition(resumed.valid && resumed.familyScene == [scene])
        precondition(resumed.collective.projects.first { $0.id == call.id }?.inspected == resumed.elapsed)
        let second = sample(resumed, holder: 1, moving: true)
        precondition(abs(first.x - second.x) < 0.01 && abs(first.y - second.y) < 0.01)
        precondition(sample(resumed, holder: 1, moving: false) == second)
        precondition(sample(resumed, holder: 1, moving: true) == second)
        // The near wrist changes at the frontal drawing. The roll must
        // stay with one hand across the swivel, including when resumed.
        var pivot = opening
        pivot.advance(1129, streets: streets)
        var previous: CGFloat?
        for _ in 0..<36 {
            _ = family.update(pivot, occupied: occupied, moving: false)
            let roll = family.layers[1].sublayers!.first { $0.name == "Stillwick.SitePlan" }!
            if let previous {
                precondition(abs(roll.position.x - previous) < roll.bounds.width * 0.18)
            }
            previous = roll.position.x
            pivot.advance(1, streets: streets)
        }
        resumed.advance(NeighbourShift.midpoint - 1, streets: streets)
        _ = family.update(resumed, occupied: occupied, moving: true)
        precondition(!family.layers.flatMap { $0.sublayers ?? [] }.contains { $0.name == "Stillwick.SitePlan" })
    }
}
