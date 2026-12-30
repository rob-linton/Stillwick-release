import AppKit

extension StoryVisual {
    static func verify(_ initial: VillageState, _ bundle: Bundle) throws {
        let march = path(initial), kind = march.scene.story!
        let panel = march.scene.panel
        let cast = CastArt.prepared(bundle: bundle, state: initial, panels: [panel])!
        let library = cast.motion!
        precondition(library.prepared)
        var books = [SpriteBook]()
        for track in march.tracks {
            guard let book = library.costume(track.page) else { preconditionFailure(track.page.name) }
            books.append(book)
            var intervals = 0, tick = initial.elapsed
            while tick < initial.elapsed + hour {
                let cue = march.cue(track, at: tick)
                precondition(cue.start == tick && cue.end > tick && cue.end <= march.scene.end)
                precondition(cue.end - tick < 600)
                tick = cue.end
                intervals += 1
                guard cue.clip != "outside" else { continue }
                let cells = book.clips[cue.clip]!.cells
                for t in cue.start..<cue.end {
                    let sample = cue.frame(track, at: t)
                    precondition(cells.indices.contains(sample.index) && sample.foot.height > 0)
                }
            }
            precondition(intervals < 30)
        }
        let positions: [Int]
        switch kind {
        case .escort: positions = Array((620-march.travel)...620)
        case .share, .flowers, .repay: positions = Array(898...902)
        default: positions = []
        }
        for offset in positions {
            let tick = initial.elapsed + offset
            let points = march.tracks.prefix(2).map { track -> CGPoint in
                let cue = march.cue(track, at: tick)
                let sample = cue.frame(track, at: tick)
                let page = books[track.index]
                let point = page.palm![page.clips[cue.clip]!.cells[sample.index]]
                let scale = sample.foot.height/200, sign: CGFloat = cue.returning ? -1 : 1
                return CGPoint(x: sample.foot.x + sign*march.lane.approach*scale*(point.x-page.sheet.pivot),
                               y: sample.foot.y + scale*(point.y-page.sheet.foot))
            }
            precondition(hypot(points[1].x-points[0].x, points[1].y-points[0].y) < 0.1, "\(kind) hands at \(offset)")
        }
        books.removeAll()
        let stage = VillageStage(panel: panel, images: cast)
        let actors = stage.layers.filter { $0.name?.hasPrefix("Stillwick.Family.") == true }
        let venue = stage.layers.first { $0.name == "Stillwick.Festival" }!
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit(); CATransaction.flush() }
        var state = initial
        for offset in [540,720,899,900,905] {
            state.advance(initial.elapsed+offset-state.elapsed, streets: streets)
            let delay = stage.update(state, moving: true)
            precondition(delay > 0)
            if offset == 899, [.share,.flowers,.repay].contains(kind) { precondition(delay == 1) }
            let visible = actors.filter { !$0.isHidden }
            precondition(visible.count == march.tracks.count)
            for (i,actor) in visible.enumerated() {
                let sprite = actor.sublayers![0]
                precondition(sprite.contents != nil && sprite.sublayers?.first?.name == "Stillwick.Ribbon.\(march.tracks[i].person.accent)")
                if offset == 540 { precondition(sprite.animation(forKey: "position") != nil) }
                let parcel = actor.sublayers!.contains { $0.name == "Stillwick.Parcel" && $0.contents != nil }
                let goods = [.share,.flowers,.repay].contains(kind)
                let carrying = goods && i == (offset < 900 ? 0 : 1) || kind == .traveller && i == 1
                precondition(parcel == carrying)
            }
            precondition(!venue.isHidden == (offset >= 620 && (kind.gathering || kind == .tea)))
        }
        let prior = actors.prefix(march.tracks.count).map { $0.sublayers![0].position }
        library.suspend()
        precondition(library.idle)
        _ = stage.update(state, moving: false)
        _ = RestingScene(stage)
        func stopped(_ layer: CALayer) {
            precondition(layer.animationKeys()?.isEmpty != false)
            layer.sublayers?.forEach(stopped)
        }
        stopped(venue)
        for (index,actor) in actors.prefix(march.tracks.count).enumerated() {
            stopped(actor)
            let sprite = actor.sublayers![0], cell = sprite.contents as! CGImage
            precondition(sprite.position == prior[index] && cell.width == 168 && cell.height == 324)
        }
        state.advance(hour-906, streets: streets)
        _ = stage.update(state, moving: false)
        precondition(actors.allSatisfy { $0.isHidden && $0.mask == nil } && venue.isHidden)
    }
}
