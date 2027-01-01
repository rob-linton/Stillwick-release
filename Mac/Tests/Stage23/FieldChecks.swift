import AppKit

@MainActor enum FieldChecks {
    static func directed() {
        precondition(FieldChart.height(0, high: 0) == 0)
        precondition(FieldChart.height(0, high: 8) == 0)
        precondition(FieldChart.height(4, high: 8) == 22)
        precondition(FieldChart.height(8, high: 8) == 44)
        precondition(FieldAtlas.angle(780) == 0 && FieldAtlas.angle(990) == .pi)
        precondition(FieldTransit.angle(849) == -FieldTransit.angle(957))
        precondition(HearingBell.tilt(780) == 0 && abs(HearingBell.tilt(1080)) < 0.0001)
        let woodcuts = InquirySubject.allCases.compactMap { FieldPaper.lesson($0)?.dataProvider?.data as Data? }
        precondition(Set(woodcuts).count == InquirySubject.allCases.count)
    }

    static func provenance(_ state: VillageState) {
        let call = state.council.assembly!, reading = call.fieldwork!
        precondition(state.valid && reading.matches(call, in: state.council),
                     "Invalid \(reading.kind) booking at tick \(state.elapsed)")
        let scene = state.familyScene.first!
        precondition(scene.people.map(\.id) == call.cast && call.start == state.elapsed)
        let source = state.council.inquiries!.events.first { $0.tick == call.event && $0.kind.rawValue == reading.kind.rawValue }!
        precondition(source.actor.id == call.cast.first && (source.peer == nil || source.peer?.id == call.cast[1]))
        if reading.kind == .inspection, let street = source.street { precondition(street == call.street) }
        if reading.kind == .finding {
            precondition(reading.before == source.before && reading.after == source.after)
        }
        var altered = state.council
        altered.inquiries?.events.removeAll { $0.tick == call.event }
        precondition(!altered.validAssembly(in: state))
        altered = state.council
        altered.mode = .compromise
        precondition(!altered.validAssembly(in: state))

        for used in [Set<NeighbourSite>(), Set(NeighbourSite.allCases)] {
            let march = FamilyMarch(scene, day: state.lineage.day, avoiding: used)
            let c = march.lane.counter
            for track in march.tracks.prefix(call.occasion == .notice ? 1 : 2) {
                let table = call.occasion == .council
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
        let scene = state.familyScene[0], detail = scene.assembly!.fieldwork!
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
            case .lesson:
                let paper = layer("Document", "contentsRect")
                let offset = point.elapsed - scene.start
                precondition(paper.contentsRect == EncounterFolio.cell(at: offset))
                precondition(paper.superlayer === stage.layers[offset < 900 ? 0 : 1])
                return [paper.position]
            case .correction:
                let after = point.elapsed >= scene.start + 900
                let posted = layers.first { $0.name == "Stillwick.Posted" }!
                precondition(after != posted.isHidden && posted.contents != nil)
                return [posted.position]
            case .opening, .inspection, .archive:
                let name = detail.kind == .opening ? "HearingBell" : detail.kind == .inspection ? "Scope" : "Leaf"
                let key = detail.kind == .archive ? "transform.rotation.y" : "transform.rotation.z"
                let pose = layer("Field." + name, key).transform
                return [CGPoint(x: pose.m11, y: pose.m12)]
            case .assessment:
                return [layer("Field.Marker", "position.x").position]
            case .finding:
                for (name,value) in [("Earlier",detail.before!),("Later",detail.after!)] {
                    if value == 0 { precondition(!layers.contains { $0.name == "Stillwick.Field." + name }) }
                    else { _ = layer("Field." + name, "transform.scale.y") }
                }
                return [layer("Field.Pointer", "position.x").position]
            }
        }
        let presenter = check(true)
        precondition(presenter == check(false) && presenter == check(true))
        point.advance(90, streets: streets)
        let listener = check(false)
        precondition(listener == check(true))
        if detail.kind.occasion == .council { precondition(presenter != listener) }
        point.advance(1800-937, streets: streets)
        _ = stage.update(point, occupied: [], moving: false)
        precondition(all(stage.layers).allSatisfy {
            ($0.name?.hasPrefix("Stillwick.Field.") != true) && $0.name != "Stillwick.Document"
        })
    }
}
