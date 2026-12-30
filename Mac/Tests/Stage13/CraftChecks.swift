import AppKit

extension CraftVisual {
    static func verify(_ initial: VillageState, _ bundle: Bundle) throws {
        let scene = initial.familyScene[0]
        let march = FamilyMarch(scene, day: initial.lineage.day, avoiding: [])
        let cast = CastArt.prepared(bundle: bundle, state: initial, panels: [scene.panel])!
        let library = cast.motion!
        precondition(library.prepared)
        checkRoute(march, library)
        let stage = VillageStage(panel: scene.panel, images: cast)
        let actors = stage.layers.filter { $0.name?.hasPrefix("Stillwick.Family.") == true }
        let exchanging = scene.place?.action == .celebrate
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit(); CATransaction.flush() }
        var state = initial
        for at in [610, 755, 899, 900, 981, 1195] {
            state.advance(initial.elapsed + at - state.elapsed, streets: CraftShots.streets)
            let delay = stage.update(state, moving: true)
            precondition(delay > 0 && state.familyScene[0].place == scene.place)
            if exchanging && at == 899 { precondition(delay == 1) }
            let visible = actors.filter { !$0.isHidden }
            precondition(visible.count == march.tracks.count)
            for (i, layer) in visible.enumerated() {
                let sprite = layer.sublayers![0]
                let name = "Stillwick.Ribbon.\(march.tracks[i].person.accent)"
                precondition(sprite.contents != nil && sprite.sublayers?.first?.name == name)
                precondition(sprite.animation(forKey: "contentsRect") != nil)
                let travelling = at < 620 || at >= 1180
                precondition((sprite.animation(forKey: "position") != nil) == travelling)
                let gift = layer.sublayers!.contains { $0.name == "Stillwick.Parcel" && $0.contents != nil }
                precondition(gift == (exchanging && i == (at < 900 ? 0 : 1)))
            }
        }
        library.suspend()
        precondition(library.idle)
        _ = stage.update(state, moving: false)
        _ = RestingScene(stage)
        for actor in actors.prefix(march.tracks.count) {
            let sprite = actor.sublayers![0], cell = sprite.contents as! CGImage
            precondition(cell.width == 192 && cell.height == 324 && sprite.animationKeys()?.isEmpty != false)
        }
        state.advance(scene.end-state.elapsed-1, streets: CraftShots.streets)
        _ = stage.update(state, moving: false)
        precondition(actors.allSatisfy { $0.isHidden && $0.mask == nil })
    }

    private static func checkRoute(_ march: FamilyMarch, _ library: MotionLibrary) {
        let scene = march.scene
        var hands = [CGPoint]()
        for track in march.tracks {
            guard let book = library.costume(track.page) else { preconditionFailure(track.page.name) }
            precondition(max(book.image.width, book.image.height) <= 4096)
            precondition(Set(book.clips.keys) == PlaceWorkerPage.clips(track.page.name))
            var start = scene.start, count = 0
            while start < scene.end {
                let cue = march.cue(track, at: start)
                precondition(cue.start == start && cue.end > start && cue.end <= scene.end)
                start = cue.end
                count += 1
                guard cue.clip != "outside" else { continue }
                let cells = book.clips[cue.clip]!.cells
                for tick in cue.start..<cue.end {
                    let pose = cue.frame(track, at: tick)
                    precondition(cells.indices.contains(pose.index) && pose.foot.height > 0)
                    if scene.place?.action == .celebrate && (899...901).contains(tick-scene.start) {
                        let palm = book.palm![cells[pose.index]]
                        let scale = pose.foot.height/200
                        let direction = march.lane.approach * (cue.returning ? -1 : 1)
                        hands.append(CGPoint(x: pose.foot.x + direction*scale*(palm.x-book.sheet.pivot),
                                             y: pose.foot.y + scale*(palm.y-book.sheet.foot)))
                    }
                }
            }
            precondition(count == 7)
        }
        if scene.place?.action == .celebrate {
            precondition(hands.count == 6)
            let pin = march.lane.counter
            precondition(hands.allSatisfy { hypot($0.x-pin.x, $0.y-pin.y+pin.height*0.53) < 0.1 })
        }
    }
}
