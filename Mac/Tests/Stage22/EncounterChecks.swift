import AppKit

@MainActor enum EncounterChecks {
    /// Directed checks never write appointments into a village. Compare
    /// the four changes and the two possible responses to the same change.
    static func directed() {
        var sheets = Set<Data>()
        for condition in CouncilCondition.allCases {
            for decision: CouncilChoice in [.acceptTerms, .refuseTerms] {
                let detail = AssemblyEncounter(kind: .amendment, motion: 1, choice: decision, condition: condition)
                let call = AssemblyCall(occasion: .petition, street: .market, start: 1800, event: 900,
                                        cast: [1,2], policy: .rotation, dissenters: [], encounter: detail)
                let strip = EncounterFolio.sheet(call, detail: detail)!
                precondition(sheets.insert(strip.dataProvider!.data! as Data).inserted)
            }
        }
        let closed = EncounterFolio.cell(at: 0), open = EncounterFolio.cell(at: 900)
        precondition(closed == EncounterFolio.cell(at: 1799) && closed != open)
        for t in 0..<1800 {
            let x = EncounterFolio.cell(at: t)
            precondition(x.minX >= 0 && x.maxX <= 1 && x.width == closed.width)
            if (842...941).contains(t) { precondition(x == open) }
            let p = EncounterInstrument.pressure(t)
            precondition((-1...1).contains(p))
            if t < 774 || t >= 1029 { precondition(p == 0) }
        }
        precondition(EncounterInstrument.pressure(851) == 1 && EncounterInstrument.pressure(989) == -1)
        gripPositions()
    }

    private static func gripPositions() {
        let line = Lineage(seed: 71)
        let people = [LifeTrade.elder, .post, .teacher, .fisher].map { line.holder($0)! }
        for street in Visit.allCases {
            for kind in AssemblyEncounter.Kind.allCases {
                let detail = AssemblyEncounter(kind: kind, motion: nil, choice: nil, condition: nil)
                let group = Array(people.prefix(detail.occasion.places.upperBound))
                let cast = group.map(\.id)
                let call = AssemblyCall(occasion: detail.occasion, street: street, start: 1800,
                                        event: 900, cast: cast, policy: nil, dissenters: [], encounter: detail)
                for cart in [false,true] {
                    let scene = FamilyAppearance(panel: street.panel, start: 1800, end: 3600,
                                                 occasion: .visit, people: group, assembly: call,
                                                 cartAtMeeting: cart)
                    for used in [Set<NeighbourSite>(), Set(NeighbourSite.allCases)] {
                        let march = FamilyMarch(scene, day: line.day, avoiding: used)
                        let c = march.lane.counter
                        for track in march.tracks.prefix(2) {
                            let table = detail.occasion == .council
                            let contact = table ? (track.index == 0 ? 849 : 957) : 900
                            let cue = march.cue(track, at: scene.start + contact)
                            precondition(cue.sharePlan && cue.frame(track, at: scene.start + contact).index == 12)
                            let face = march.lane.approach * (cue.returning ? -1 : 1)
                            let x = track.stop.x + face*44*track.stop.height/200
                            let y = track.stop.y - 102*track.stop.height/200
                            precondition(abs(x - c.x + (table ? face*31*c.height/200 : 0)) < 0.001)
                            precondition(abs(y - c.y + 102*c.height/200) < 0.001)
                        }
                    }
                }
            }
        }
    }

    static func provenance(_ state: VillageState) {
        let call = state.council.assembly!, reading = call.encounter!
        precondition(state.valid && reading.matches(call, in: state.council),
                     "Invalid \(reading.kind) booking at tick \(state.elapsed)")
        let scene = state.familyScene.first!
        precondition(scene.people.map(\.id) == call.cast && call.start == state.elapsed)
        var altered = state.council
        if reading.kind == .lesson {
            let people = scene.people
            precondition(people[1].birth - people[0].birth >= 12 * 360)
            precondition(people.allSatisfy { SocialLedger.mobile($0, day: state.lineage.day) })
            altered.outlook?.changes.removeAll { $0.tick == call.event }
        } else {
            altered.events.removeAll { $0.tick == call.event }
        }
        precondition(!altered.validAssembly(in: state))
        altered = state.council
        altered.mode = .governance
        precondition(!altered.validAssembly(in: state))
        altered.mode = .persuasion
        let debate = reading.kind == .debate || reading.kind == .evidence
        precondition(altered.validAssembly(in: state) == debate)
        altered.mode = .history
        precondition(altered.validAssembly(in: state) == (reading.kind != .amendment))
        altered.mode = .amendments
        precondition(altered.validAssembly(in: state) == (reading.kind != .lesson))

        let booked = NeighbourPlan(state).bookings.compactMap { state.lineage.holder($0.person.role)?.id }
        precondition(Set(call.cast).isDisjoint(with: booked))
        if let worker = state.neighbourhood.production?.worker { precondition(!call.cast.contains(worker)) }

        let march = FamilyMarch(scene, day: state.lineage.day, avoiding: [])
        for track in march.tracks {
            var t = scene.start
            while t < scene.end {
                let cue = march.cue(track, at: t)
                precondition(cue.start == t && cue.end > t && cue.end <= scene.end)
                precondition(march.cue(track, at: cue.end - 1) == cue)
                t = cue.end
            }
        }
    }

    static func motion(_ state: VillageState, streets: District, bundle: Bundle) throws {
        try AssemblyChecks.handoff(state, streets: streets, bundle: bundle)
        let scene = state.familyScene[0], detail = scene.assembly!.encounter!
        var point = state
        point.advance(847, streets: streets)
        let art = CastArt.prepared(bundle: bundle, state: point, panels: [scene.panel])!
        let stage = FamilyStage(panel: scene.panel, images: art)
        func all(_ roots: [CALayer]) -> [CALayer] {
            roots + roots.flatMap { all($0.sublayers ?? []) }
        }
        func check(_ moving: Bool) -> [CGPoint] {
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            defer { CATransaction.commit() }
            _ = stage.update(point, occupied: [], moving: moving)
            let layers = all(stage.layers)
            if !moving { precondition(layers.allSatisfy { $0.animationKeys() == nil }) }
            func layer(_ name: String, _ key: String) -> CALayer {
                let selected = layers.filter { $0.name == "Stillwick." + name }
                precondition(selected.count == 1 && selected.first!.contents != nil)
                let result = selected.first!
                precondition((result.animation(forKey: key) != nil) == moving)
                return result
            }
            switch detail.kind {
            case .lesson, .amendment:
                let paper = layer("Document", "contentsRect")
                let offset = point.elapsed - scene.start
                precondition(paper.contentsRect == EncounterFolio.cell(at: offset))
                precondition(paper.superlayer === stage.layers[offset < 900 ? 0 : 1])
                return [paper.position]
            case .debate:
                _ = layer("Beam", "transform.rotation.z")
                let a = layer("LeftPan", "position"), b = layer("RightPan", "position")
                precondition(abs(a.position.y + b.position.y - 2*EncounterBalance.pivot) < 0.001)
                return [a.position, b.position]
            case .evidence: return [layer("Glass", "position").position]
            }
        }
        let presenter = check(true)
        precondition(presenter == check(false) && presenter == check(true))
        point.advance(90, streets: streets)
        let listener = check(false)
        precondition(listener == check(true))
        if detail.occasion == .council { precondition(presenter != listener) }
        point.advance(1800-937, streets: streets)
        _ = stage.update(point, occupied: [], moving: false)
        precondition(all(stage.layers).allSatisfy {
            !["Stillwick.Beam","Stillwick.Glass","Stillwick.Document"].contains($0.name ?? "")
        })
    }
}
