import AppKit

/// Extend the native Stage 06 compositor. The private accelerated village
/// supplies real appointments without touching a desktop, clock or ledger.
@main @MainActor enum FamilyVisual {
    static let streets = District(StreetPanel.allCases)
    static let hour = NeighbourShift.duration

    static func main() async throws {
        let args = CommandLine.arguments
        let bundle = Bundle(path: args[1])!
        let examples = samples()
        if args.contains("--preview") {
            let directory = URL(fileURLWithPath: args[3])
            for name in examples.keys.sorted() {
                try await render(examples[name]!, name: name, bundle: bundle, directory: directory)
            }
        } else if args.contains("--reel") {
            for (name, first, count) in reel {
                try await render(examples[name]!, name: name, bundle: bundle, directory: nil, at: first, count: count)
            }
        } else if args.contains("--movie") {
            try await render(examples[args[3]]!, name: args[3], bundle: bundle, directory: nil)
        } else {
            let panels = Set(examples.values.compactMap { $0.familyScene.first?.panel })
            precondition(panels == Set(StreetPanel.allCases))
            precondition(reel.allSatisfy { examples[$0.0] != nil })
            let pip = ["child", "adolescent", "newBaker"].map { march(in: examples[$0]!).tracks[0] }
            precondition(pip.allSatisfy { $0.person.id == 7 && $0.person.accent == pip[0].person.accent })
            precondition(pip.map(\.page) == [.outfit("child"), .outfit("youth"), .outfit("successor")])
            let scaled = ["child", "adolescent", "newBaker"].map { name -> CGFloat in
                let path = march(in: examples[name]!)
                return path.tracks[0].stop.height / path.lane.counter.height
            }
            precondition(scaled[0] < scaled[1] && scaled[1] < scaled[2])
            let adoption = march(in: examples["adoption"]!)
            precondition(!adoption.tracks.contains { [.outfit("parent"), .outfit("father")].contains($0.page) })
            let newborn = march(in: examples["birth"]!)
            precondition([.outfit("parent"), .outfit("father")].contains(newborn.tracks[0].page))
            for name in examples.keys.sorted() {
                let state = examples[name]!
                if name == "oven" {
                    autoreleasepool { verifyOven(state, bundle: bundle) }
                    continue
                }
                print(name, state.elapsed, state.familyScene[0].panel, state.familyScene[0].people.map(\.name))
                try autoreleasepool { try verify(state, bundle: bundle) }
            }
            print("Family poses, presentations, masks and pause checks passed.")
        }
    }

    static func samples() -> [String: VillageState] {
        var state = VillageState(seed: 71, streets: streets)
        state.setPace(.generations)
        var result = [String: VillageState]()
        for _ in 0..<(24 * 135) {
            defer { state.advance(hour, streets: streets) }
            guard let scene = state.familyScene.first, scene.post == nil, scene.place == nil, let person = scene.people.first else { continue }
            var name = scene.occasion.rawValue
            if scene.occasion == .work { name = person.trade!.rawValue }
            if result[name] == nil { result[name] = state }
            if scene.occasion == .lesson, person.id == 7 {
                let stage = person.stage(on: state.lineage.day).rawValue
                if result[stage] == nil { result[stage] = state }
                if scene.people.last?.trade == .baker && result["baking"] == nil {
                    result["baking"] = state
                }
            }
            if scene.occasion == .succession && person.id == 7 { result["newBaker"] = state }
            if result["newBaker"] != nil && result["funeral"] != nil && result["birth"] != nil { break }
        }
        if let handover = result["newBaker"] {
            result["oven"] = firstShift(after: handover)
        }
        return result
    }

    static func march(in state: VillageState) -> FamilyMarch {
        let scene = state.familyScene[0]
        return FamilyMarch(scene, day: state.lineage.day, avoiding: Set(NeighbourPlan(state).bookings.map(\.site)))
    }

    static func verify(_ snapshot: VillageState, bundle: Bundle) throws {
        let path = march(in: snapshot), scene = path.scene, panel = scene.panel
        var state = snapshot
        state.advance(900, streets: streets)
        precondition(state.familyScene.first?.people.map(\.id) == scene.people.map(\.id))
        precondition((1...5).contains(path.tracks.count))
        let cast = CastArt.prepared(bundle: bundle, state: state, panels: [panel])!
        let library = cast.motion!
        precondition(library.prepared && !cast.lapels.isEmpty)
        let stage = VillageStage(panel: panel, images: cast)
        for track in path.tracks {
            let page = track.page
            guard let book = library.costume(page) else { preconditionFailure(page.name) }
            if case .outfit = page {
                precondition(book.neck != nil && book.palm != nil)
                precondition(book.clips.values.allSatisfy { $0.fps == 24 })
            }
            var cursor = scene.start
            while cursor < scene.end {
                let cue = path.cue(track, at: cursor)
                precondition(cue.start == cursor && cue.end > cursor && cue.end <= scene.end)
                cursor = cue.end
                guard cue.clip != "outside" else { continue }
                let cells = book.clips[cue.clip]!.cells
                if cue.clip == "walk" {
                    let from = cue.frame(track, at: cue.start), to = cue.frame(track, at: cue.end)
                    precondition(from.index == 0 && to.index == 0)
                    precondition(abs(to.foot.x - (cue.returning ? track.entry : track.stop).x) < 0.001)
                }
                for tick in cue.start..<cue.end {
                    let pose = cue.frame(track, at: tick)
                    precondition(cells.indices.contains(pose.index) && pose.foot.y.isFinite)
                }
            }
        }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit(); CATransaction.flush() }
        let actors = stage.layers.filter { $0.name?.hasPrefix("Stillwick.Family.") == true }
        var walking = snapshot
        walking.advance(514, streets: streets)
        precondition(stage.update(walking, moving: true) > 0)
        for (index, actor) in actors.enumerated() where index < path.tracks.count {
            let sprite = actor.sublayers![0]
            let steps = sprite.animation(forKey: "position") as! CAKeyframeAnimation
            precondition(steps.duration <= 10 && steps.repeatCount == 0)
            let positions = steps.values as! [NSValue]
            let now = Int((steps.timeOffset * 60).rounded())
            precondition(positions[now].pointValue == sprite.position)
            precondition(sprite.sublayers![0].animation(forKey: "position") != nil)
        }
        precondition(stage.update(state, moving: true) > 0)
        let present = actors.filter { !$0.isHidden }
        precondition(present.count == scene.people.count)
        let positions = present.map { $0.sublayers![0].position }
        for (index, layer) in present.enumerated() {
            let sprite = layer.sublayers![0]
            precondition(sprite.contents != nil && layer.mask?.contents != nil)
            precondition(sprite.sublayers?.first?.name == "Stillwick.Ribbon.\(scene.people[index].accent)")
            if let motion = sprite.animation(forKey: "contentsRect") as? CAKeyframeAnimation {
                precondition(motion.duration <= 10 && motion.repeatCount == 0)
                let rects = motion.values as! [NSValue]
                precondition(rects[Int((motion.timeOffset*60).rounded())].rectValue == sprite.contentsRect)
            }
        }
        library.suspend()
        precondition(library.idle)
        _ = stage.update(state, moving: false)
        _ = RestingScene(stage)
        for (index, layer) in present.enumerated() {
            let sprite = layer.sublayers![0]
            let image = sprite.contents as! CGImage
            precondition(image.width == 168 && image.height == 324 && sprite.contentsRect.width == 1)
            precondition(positions[index] == sprite.position)
            precondition((sprite.animationKeys() ?? []).isEmpty)
            precondition((sprite.sublayers![0].animationKeys() ?? []).isEmpty)
        }
        state.advance(899, streets: streets)
        _ = stage.update(state, moving: false)
        for actor in actors {
            let sprite = actor.sublayers![0]
            precondition(actor.isHidden && sprite.contents == nil && actor.mask == nil)
        }
    }
}
