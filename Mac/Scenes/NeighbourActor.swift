import AppKit
import QuartzCore

/// The worker and any equipment share one booking and one deadline.
@MainActor
final class NeighbourActor {
    var stage: CALayer { figure.stage }
    let fishing: FishingStage?
    let station: Workstation?
    private let figure: StreetFigure
    private var current: NeighbourCue?

    init(_ person: Neighbour, size: CGSize) {
        station = WorkRoutine.hasStation(person) ? Workstation(person, size: size) : nil
        fishing = person == .fisher ? FishingStage() : nil
        fishing?.stage.bounds = CGRect(origin: .zero, size: size)
        figure = StreetFigure("Stillwick.Neighbour." + person.rawValue, size: size)
    }

    var present: Bool { !stage.isHidden && figure.sprite.contents != nil }
    var passing: Bool { present && (current?.clip == "pass" || current?.clip == "offer") }

    func hide() {
        guard !stage.isHidden else { return }
        fishing?.hide()
        station?.hide()
        figure.hide()
        current = nil
    }

    func show(_ cue: NeighbourCue, at tick: Int, moving: Bool, images: CastArt) {
        if cue.clip == "outside" { hide(); return }
        if moving && current == cue {
            if cue.station != nil && station?.stage.isHidden == true {
                station?.show(cue, at: tick, moving: true, images: images)
            }
            return
        }
        let drawing = cue.drawing
        let book = images.motion?.drawing(drawing) ?? (current?.drawing == drawing ? figure.last : nil)
        guard let book, book.clips[cue.clip] != nil else {
            if !moving || current?.booking != cue.booking { hide() }
            return
        }
        current = moving ? cue : nil
        let lane = cue.booking.site.lane
        stage.zPosition = lane.z + (cue.booking.keeper ? 0 : 0.01)
        figure.show(book, named: drawing.name, clip: cue.clip, timing: cue.start..<cue.end, at: tick,
                    moving: moving, images: images, lane: lane, facing: cue.facing,
                    ribbon: cue.booking.ribbon, frame: cue.frame)
        fishing?.show(cue, at: tick, moving: moving, book: book)
        station?.show(cue, at: tick, moving: moving, images: images)
    }
}
