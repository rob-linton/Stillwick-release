import AppKit

/// The parcel belongs to a wrist in the figure's masked stage. On a slope
/// the load changes size with its carrier. At half past both grips coincide.
/// This projection never moves goods or writes to the village.
@MainActor final class StoryParcel {
    private let item = CALayer()
    private var active: FamilyCue?

    func clear() {
        active = nil
        item.removeFromSuperlayer()
        item.removeAllAnimations()
        item.contents = nil
    }

    func show(_ march: FamilyMarch, at tick: Int, moving: Bool, actors: [StreetFigure],
              books: [Int: SpriteBook]) {
        let lantern = march.scene.place?.action == .celebrate
        let plan = march.scene.gathering?.kind
        let assembly = march.scene.assembly
        let folio = assembly?.encounter
        let lesson = assembly?.fieldwork?.kind == .lesson
        let unfolding = folio != nil || lesson
        let story = march.scene.post == .visit ? StoryKind.share : march.scene.story
        let carries = story.map { [.share, .repay, .flowers, .traveller].contains($0) } ?? false
        guard lantern || carries || plan != nil || assembly != nil, march.tracks.count >= 2 else { return }
        let exchange = story != .traveller, half = march.scene.start + NeighbourShift.midpoint
        if assembly?.occasion == .notice && tick >= half { clear(); return }
        let id = exchange && tick < half ? 0 : 1
        let track = march.tracks[id], cue = march.cue(track, at: tick)
        guard let book = books[id], cue.clip != "outside" else { clear(); return }
        if moving, active == cue, item.superlayer === actors[id].stage { return }
        active = moving ? cue : nil
        item.removeAllAnimations()
        item.name = assembly != nil ? "Stillwick.Document" : plan == nil ? "Stillwick.Parcel" : "Stillwick.SitePlan"
        if item.contents == nil {
            if lesson, let detail = assembly?.fieldwork {
                item.contents = FieldPaper.lesson(detail.subject)
            } else if let assembly, let folio {
                item.contents = EncounterFolio.sheet(assembly, detail: folio)
            } else if let assembly {
                item.contents = AssemblyPaper.drawing(assembly)
            } else if let plan {
                item.contents = GatheringPlan.sheet(plan)
            } else if lantern {
                item.contents = StoryInk.lantern()
            } else if march.scene.post == .visit, let goal = march.scene.ambition {
                item.contents = StoryInk.package(goal)
            } else if let story {
                item.contents = StoryInk.parcel(story, delivery: march.scene.cooperation == .delivery)
            }
        }
        if item.superlayer !== actors[id].stage { actors[id].stage.addSublayer(item) }
        item.anchorPoint = CGPoint(x: 0.5, y: story == .flowers ? 0.27 : 0.84)
        func page(at time: Int) -> CGRect {
            let offset = time - march.scene.start
            if unfolding { return EncounterFolio.cell(at: offset) }
            if plan != nil { return GatheringPlan.cell(at: offset) }
            return CGRect(x: 0, y: 0, width: 1, height: 1)
        }
        item.contentsRect = page(at: tick)
        let paper = unfolding ? EncounterFolio.size : plan != nil
            ? CGSize(width: GatheringPlan.width, height: GatheringPlan.height)
            : CGSize(width: 48, height: 48)
        let ground = StreetJourney.size(for: march.scene.panel).height

        func carry(_ time: Int) -> (position: CGPoint, bounds: CGRect) {
            let frame = cue.frame(track, at: time)
            let strip = book.clips[cue.clip]!.cells
            // The turn book changes its nearest hand when facing the
            // viewer. Follow the far wrist in the mirrored first half so
            // the rolled plan stays on the same side of the coat.
            let turning = (plan != nil || assembly != nil) && cue.clip == "turn" && frame.index > 0
            let cell = strip[turning ? max(frame.index, strip.count - 1 - frame.index) : frame.index]
            let hand = book.palm?[cell] ?? CGPoint(x: book.sheet.pivot, y: book.sheet.foot - 94)
            let unit = frame.foot.height / 200
            let direction = march.lane.approach * (cue.returning ? -1 : 1)
            let x = frame.foot.x + (hand.x - book.sheet.pivot)*unit*direction
            let y = ground-frame.foot.y + (book.sheet.foot-hand.y)*unit
            let size = unit * march.lane.counter.height / track.stop.height
            let bounds = CGRect(x: 0, y: 0, width: size * paper.width, height: size * paper.height)
            return (CGPoint(x: x, y: y), bounds)
        }

        let frame = carry(tick)
        item.position = frame.position
        item.bounds = frame.bounds
        guard moving, cue.clip != "stand" else { return }
        // Split at the commitment. The new carrier's retreat uses their own
        // elbow and scale, even when the last call came before the handoff.
        let start = exchange && id == 1 ? max(half, cue.start) : cue.start
        let end = exchange && id == 0 ? min(half, cue.end) : cue.end
        let samples = (start..<end).map(carry)
        let origin = item.convertTime(CACurrentMediaTime(), from: nil)
        func play(_ key: String, _ frames: [NSValue]) {
            let a = CAKeyframeAnimation(keyPath: key)
            a.calculationMode = .discrete
            a.values = frames
            a.beginTime = origin
            a.duration = Double(end-start)/Double(VillageClock.rate)
            a.timeOffset = Double(tick-start)/Double(VillageClock.rate)
            a.preferredFrameRateRange = CAFrameRateRange(minimum: 12, maximum: 60, preferred: 30)
            a.fillMode = .forwards
            a.isRemovedOnCompletion = false
            item.add(a, forKey: key)
        }
        play("position", samples.map { NSValue(point: $0.position) })
        if (plan != nil || unfolding) && cue.sharePlan {
            play("contentsRect", (start..<end).map { NSValue(rect: page(at: $0)) })
        }
        if cue.clip == "walk" { play("bounds", samples.map { NSValue(rect: $0.bounds) }) }
    }
}
