import AppKit

extension PostVisual {
    static func verify(_ initial: VillageState, _ bundle: Bundle) throws {
        let march = path(initial), action = march.scene.post!
        let panel = march.scene.panel
        let cast = CastArt.prepared(bundle: bundle, state: initial, panels: [panel])!
        let library = cast.motion!
        precondition(library.prepared)
        try appointments(march, library)
        let stage = VillageStage(panel: panel, images: cast)
        let castLayers = stage.layers.filter { $0.name?.hasPrefix("Stillwick.Family.") == true }
        let furniture = stage.layers.first { $0.name == "Stillwick.PostFurniture" }!
        let furnished = [.write,.post,.sort,.reply,.garden,.shop,.feed].contains(action)
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit(); CATransaction.flush() }
        var state = initial
        for at in [610,720,899,900,910] {
            state.advance(initial.elapsed + at - state.elapsed, streets: streets)
            let delay = stage.update(state, moving: true)
            precondition(delay > 0)
            if action == .visit && at == 899 { precondition(delay == 1) }
            let visible = castLayers.filter { !$0.isHidden }
            precondition(visible.count == march.tracks.count)
            precondition(furniture.isHidden == !(furnished && at >= 620))
            if !furniture.isHidden {
                precondition(furniture.animation(forKey: "opacity") != nil)
                let parts = furniture.sublayers!
                precondition((1...2).contains(parts.count))
                precondition(parts.allSatisfy { $0.contents != nil })
                if [.feed,.shop,.post].contains(action) {
                    precondition(parts.last?.animationKeys()?.isEmpty == false)
                }
            }
            for (i, layer) in visible.enumerated() {
                let sprite = layer.sublayers![0]
                let ribbon = "Stillwick.Ribbon.\(march.tracks[i].person.accent)"
                precondition(sprite.contents != nil && sprite.sublayers?.first?.name == ribbon)
                if at == 610 { precondition(sprite.animation(forKey: "position") != nil) }
                let parcel = layer.sublayers!.contains { $0.name == "Stillwick.Parcel" && $0.contents != nil }
                precondition(parcel == (action == .visit && i == (at < 900 ? 0 : 1)))
            }
        }
        library.suspend()
        precondition(library.idle)
        _ = stage.update(state, moving: false)
        _ = RestingScene(stage)
        stopped(furniture)
        for actor in castLayers.prefix(march.tracks.count) {
            stopped(actor)
            let drawing = actor.sublayers![0].contents as! CGImage
            precondition(drawing.width == 168 && drawing.height == 324)
        }
        state.advance(initial.elapsed + hour - state.elapsed - 1, streets: streets)
        _ = stage.update(state, moving: false)
        precondition(castLayers.allSatisfy { $0.isHidden && $0.mask == nil })
        precondition(furniture.isHidden && furniture.sublayers?.isEmpty != false)
    }

    private static func stopped(_ layer: CALayer) {
        precondition(layer.animationKeys()?.isEmpty != false)
        layer.sublayers?.forEach(stopped)
    }

    /// Validate every sampled cel and all linked wrists. This function
    /// returns before checking suspension, releasing the test's references.
    private static func appointments(_ march: FamilyMarch, _ library: MotionLibrary) throws {
        let action = march.scene.post!
        var books = [SpriteBook]()
        for track in march.tracks {
            guard let page = library.costume(track.page) else { preconditionFailure(track.page.name) }
            books.append(page)
            precondition(max(page.image.width, page.image.height) <= 4096)
            var t = march.scene.start, count = 0
            while t < march.scene.end {
                let cue = march.cue(track, at: t)
                precondition(cue.start == t && cue.end > t && cue.end <= march.scene.end)
                t = cue.end
                count += 1
                guard cue.clip != "outside" else { continue }
                let cells = page.clips[cue.clip]!.cells
                for tick in cue.start..<cue.end {
                    let pose = cue.frame(track, at: tick)
                    precondition(cells.indices.contains(pose.index) && pose.foot.height > 0)
                }
            }
            precondition(count <= (march.tracks.count == 1 ? 7 : 20))
        }
        let contact: ClosedRange<Int>
        switch action {
        case .visit: contact = 898...902
        case .together: contact = (620-march.travel)...620
        default: return
        }
        for offset in contact {
            let tick = march.scene.start + offset
            let palms = march.tracks.map { track -> CGPoint in
                let cue = march.cue(track, at: tick)
                let pose = cue.frame(track, at: tick)
                let book = books[track.index], cel = book.clips[cue.clip]!.cells[pose.index]
                let hand = book.palm![cel], scale = pose.foot.height / 200
                let facing = march.lane.approach * (cue.returning ? -1 : 1)
                return CGPoint(x: pose.foot.x + facing*scale*(hand.x-book.sheet.pivot),
                               y: pose.foot.y + scale*(hand.y-book.sheet.foot))
            }
            precondition(hypot(palms[0].x-palms[1].x, palms[0].y-palms[1].y) < 0.1,
                         "\(action) wrists at \(offset)")
        }
    }
}
