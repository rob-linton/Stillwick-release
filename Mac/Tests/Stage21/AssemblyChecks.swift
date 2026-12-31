import AppKit

@MainActor enum AssemblyChecks {
    static func coverage() {
        let line = Lineage(seed: 71)
        let people = [LifeTrade.elder, .post, .fisher, .teacher].map { line.holder($0)! }
        var stamps = Set<Data>()
        for policy in CouncilPolicy.allCases {
            let picture = AssemblyTable.drawing(policy)!
            precondition(stamps.insert(picture.dataProvider!.data! as Data).inserted)
        }
        for street in Visit.allCases {
            for kind in AssemblyCall.Occasion.allCases {
                for count in kind.places {
                    let group = Array(people.prefix(count))
                    let call = AssemblyCall(occasion: kind, street: street, start: 1800, event: 900,
                                            cast: group.map(\.id), policy: nil,
                                            dissenters: group.map(\.id))
                    for cart in [true, false] {
                        let scene = FamilyAppearance(panel: street.panel, start: 1800, end: 3600,
                                                     occasion: .visit, people: group,
                                                     assembly: call, cartAtMeeting: cart)
                        geometry(scene, day: line.day, occupied: [])
                        geometry(scene, day: line.day, occupied: Set(NeighbourSite.allCases))
                    }
                }
            }
        }
    }

    private static func geometry(_ scene: FamilyAppearance, day: Int, occupied: Set<NeighbourSite>) {
        let march = FamilyMarch(scene, day: day, avoiding: occupied)
        let area = StreetJourney.size(for: scene.panel)
        let call = scene.assembly!
        for track in march.tracks {
            var tick = scene.start, walks = 0
            while tick < scene.end {
                let cue = march.cue(track, at: tick)
                precondition(cue.start == tick && cue.end > tick && cue.end <= scene.end)
                precondition(march.cue(track, at: cue.end-1) == cue)
                if cue.clip == "walk" { walks += 1 }
                tick = cue.end
            }
            precondition(walks == 2 && track.stop.x < area.width && track.stop.y < area.height)
            let contact = scene.start + NeighbourShift.midpoint
            if call.occasion != .council && (call.occasion != .notice || track.index == 0) {
                let grip = march.cue(track, at: contact)
                precondition(grip.sharePlan && grip.frame(track, at: contact).index == 12)
                let sign = march.lane.approach * (grip.returning ? -1 : 1)
                let palmX = track.stop.x + sign * track.stop.height * 44/200
                let palmY = track.stop.y - track.stop.height * 102/200
                let mark = march.lane.counter
                precondition(abs(palmX-mark.x) < 0.01 && abs(palmY-mark.y+mark.height*102/200) < 0.01)
            }
        }
        let order = march.tracks.sorted { ($0.stop.x - $1.stop.x) * march.lane.approach > 0 }
        for tick in stride(from: scene.start, to: scene.end, by: 3) {
            let positions = order.compactMap { track -> CGFloat? in
                let cue = march.cue(track, at: tick)
                return cue.clip == "outside" ? nil : cue.frame(track, at: tick).foot.x
            }
            for (a,b) in zip(positions, positions.dropFirst()) {
                precondition((a - b) * march.lane.approach > 0, "Walkers crossed")
            }
        }
    }

    static func handoff(_ opening: VillageState, streets: District, bundle: Bundle) throws {
        let call = opening.council.assembly!, scene = opening.familyScene.first!
        precondition(opening.valid && scene.assembly == call && scene.people.map(\.id) == call.cast)
        var state = opening
        state.advance(899, streets: streets)
        let art = CastArt.prepared(bundle: bundle, state: state, panels: [scene.panel])!
        let family = FamilyStage(panel: scene.panel, images: art)
        func sample(_ point: VillageState, moving: Bool) -> CGPoint? {
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            defer { CATransaction.commit() }
            let delay = family.update(point, occupied: [], moving: moving)
            let after = point.elapsed >= scene.start + 900
            let layers = family.layers.flatMap { $0.sublayers ?? [] }
            if !moving {
                precondition((family.layers + layers).allSatisfy { $0.animationKeys() == nil })
            }
            let papers = layers.filter { $0.name == "Stillwick.Document" }
            let posted = layers.first { $0.name == "Stillwick.Posted" }!
            if call.occasion == .council {
                precondition(papers.isEmpty && posted.isHidden)
                return nil
            }
            if !after { precondition(delay == 1) }
            if call.occasion == .notice && after {
                precondition(papers.isEmpty && !posted.isHidden && posted.contents != nil)
                return posted.position
            }
            precondition(papers.count == 1)
            let document = papers[0]
            precondition(document.superlayer === family.layers[after ? 1 : 0])
            if !moving { precondition(document.superlayer!.mask!.frame.contains(document.frame)) }
            return document.position
        }
        let left = sample(state, moving: true)
        let bytes = try JSONEncoder().encode(state)
        var resumed = try JSONDecoder().decode(VillageState.self, from: bytes)
        precondition(resumed.valid && resumed.familyScene == [scene])
        resumed.advance(1, streets: streets)
        precondition(resumed.valid && resumed.familyScene == [scene])
        let right = sample(resumed, moving: true)
        if let left, let right {
            precondition(abs(left.x-right.x) < 0.01 && abs(left.y-right.y) < 0.01)
        }
        precondition(sample(resumed, moving: false) == right && sample(resumed, moving: true) == right)
        resumed.advance(NeighbourShift.midpoint, streets: streets)
        _ = family.update(resumed, occupied: [], moving: true)
        let old = family.layers.first { $0.name == "Stillwick.Assembly" }!
        precondition(old.isHidden && old.animationKeys() == nil && old.sublayers!.allSatisfy { $0.contents == nil })
    }
}
