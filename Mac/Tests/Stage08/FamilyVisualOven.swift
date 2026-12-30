import AppKit

extension FamilyVisual {
    static func oven(in state: VillageState) -> NeighbourPlan.Booking? {
        NeighbourPlan(state).bookings.first { $0.pipAtOven && $0.job != nil }
    }

    static func firstShift(after snapshot: VillageState) -> VillageState {
        var state = snapshot
        for _ in 0..<96 {
            state.advance(hour, streets: streets)
            if oven(in: state) != nil { return state }
        }
        preconditionFailure("No baking shift in four days after succession")
    }

    static func verifyOven(_ snapshot: VillageState, bundle: Bundle) {
        let job = oven(in: snapshot)!, panel = job.site.lane.panel
        print("Pip's bakery", snapshot.elapsed, panel)
        var state = snapshot
        state.advance(NeighbourShift.midpoint, streets: streets)
        precondition(state.lineage.holder(.baker)?.id == 7)
        let cue = job.cue(at: state.elapsed)
        precondition(cue.page == .job(.baker, .action) && cue.drawing.name == "Successor-baker-action")
        let cast = CastArt.prepared(bundle: bundle, state: state, panels: [panel])!
        let library = cast.motion!
        let book = library.drawing(cue.drawing)!
        precondition(library.drawing(cue.page) == nil)
        let stage = VillageStage(panel: panel, images: cast)
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit(); CATransaction.flush() }
        precondition(stage.update(state, moving: true) > 0)
        let baker = stage.layers.first { $0.name == "Stillwick.Neighbour.baker" }!
        let sprite = baker.sublayers![0]
        precondition(!baker.isHidden && (sprite.contents as! CGImage) === book.image)
        precondition(sprite.sublayers!.first!.name == "Stillwick.Ribbon.7")
        let rect = sprite.contentsRect
        let reference = cast.restingCell(cue.drawing, book: book, rect: rect)!
        library.suspend()
        _ = stage.update(state, moving: false)
        _ = RestingScene(stage)
        let held = sprite.contents as! CGImage
        precondition((held.dataProvider!.data! as Data) == (reference.dataProvider!.data! as Data))
        precondition(sprite.animationKeys()?.isEmpty ?? true)

        // The oven stays put during the handover. All seven books with
        // a person in them use the established cels and hand contacts.
        let pages: [NeighbourPage] = [.road(.baker), .shop(.baker), .social(.baker), .salon(.baker),
                                      .job(.baker, .prepare), .job(.baker, .action), .job(.baker, .finish)]
        for role in pages {
            autoreleasepool {
                let drawing = NeighbourPage.successor(role)
                let successor = SpriteBook(drawing.name, in: bundle, requiring: role.clips, lazy: true)!
                precondition(successor.neck != nil)
                let original = SpriteBook(role.name, in: bundle, requiring: role.clips, lazy: true)!
                for clip in role.clips {
                    precondition(successor.clips[clip]!.cells.count == original.clips[clip]!.cells.count)
                    precondition(successor.clips[clip]!.fps == original.clips[clip]!.fps)
                }
            }
        }
    }
}
