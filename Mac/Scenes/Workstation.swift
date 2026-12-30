import QuartzCore

/// The same desk before and after work. The job cels already contain the
/// station, so the switch happens in the same transaction as the hands.
@MainActor
final class Workstation {
    let stage = CALayer()
    private let furniture = CALayer()
    private var last: SpriteBook?

    init(_ person: Neighbour, size: CGSize) {
        stage.name = "Stillwick.Station." + person.rawValue
        stage.bounds = CGRect(origin: .zero, size: size)
        stage.isHidden = true
        stage.addSublayer(furniture)
    }

    func hide() {
        guard !stage.isHidden else { return }
        furniture.contents = nil
        furniture.removeAllAnimations()
        stage.isHidden = true
        last = nil
    }

    func show(_ cue: NeighbourCue, at tick: Int, moving: Bool, images: CastArt) {
        guard let page = cue.station,
              let book = images.motion?.drawing(page) ?? last,
              let cells = book.clips["station"]?.cells, cells.count == 2 else { hide(); return }
        let lane = cue.booking.site.lane
        let mark = cue.booking.target, scale = mark.height * cue.booking.scale / 200
        let after = tick >= cue.booking.shift.start + NeighbourShift.midpoint
        let rect = book.sheet.rect(cells[after ? 1 : 0])
        stage.zPosition = lane.z - 0.001
        stage.isHidden = false
        furniture.removeAllAnimations()
        furniture.anchorPoint = book.sheet.anchor
        furniture.setAffineTransform(CGAffineTransform(scaleX: -lane.approach, y: 1))
        furniture.bounds = CGRect(x: 0, y: 0, width: book.sheet.width*scale, height: book.sheet.height*scale)
        furniture.position = CGPoint(x: mark.x, y: stage.bounds.height-mark.y)
        last = moving ? book : nil
        if moving {
            furniture.contents = book.image
            furniture.contentsRect = rect
        } else {
            furniture.contents = images.restingCell(page, book: book, rect: rect)
                ?? RestingScene.copyCell(book.image, rect: rect)
            furniture.contentsRect = CGRect(x: 0, y: 0, width: 1, height: 1)
        }
        guard cue.clip == "walk" else { furniture.opacity = 1; return }
        // Ease a portable stall into view while its owner is still behind
        // the entrance. Resting midway holds the corresponding opacity.
        let fade = min(30, cue.end-cue.start)
        let start = after ? cue.end-fade : cue.start
        let phase = Float(max(0, min(fade, tick-start))) / Float(fade)
        furniture.opacity = after ? 1-phase : phase
        guard moving, tick < start+fade else { return }
        let change = CABasicAnimation(keyPath: "opacity")
        change.fromValue = after ? 1 : 0
        change.toValue = after ? 0 : 1
        change.beginTime = furniture.convertTime(CACurrentMediaTime(), from: nil) + Double(start-tick)/Double(VillageClock.rate)
        change.duration = Double(fade)/Double(VillageClock.rate)
        change.isRemovedOnCompletion = false
        change.fillMode = .both
        furniture.add(change, forKey: "opacity")
    }
}
