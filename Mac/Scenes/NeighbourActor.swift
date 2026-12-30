import AppKit
import QuartzCore

/// One independently masked drawing. Core Animation owns travel and foot
/// timing between village alarms. The clock never runs in this object.
@MainActor
final class NeighbourActor {
    let stage = CALayer()
    let fishing: FishingStage?
    let station: Workstation?
    private let sprite = CALayer()
    private var current: NeighbourCue?
    private var last: SpriteBook?
    private var depth: WalkingPath.Depth?

    init(_ person: Neighbour, size: CGSize) {
        station = WorkRoutine.hasStation(person) ? Workstation(person, size: size) : nil
        fishing = person == .fisher ? FishingStage() : nil
        fishing?.stage.bounds = CGRect(origin: .zero, size: size)
        stage.name = "Stillwick.Neighbour." + person.rawValue
        stage.isHidden = true
        stage.bounds = CGRect(origin: .zero, size: size)
        stage.addSublayer(sprite)
        sprite.name = stage.name! + ".Drawing"
    }

    var present: Bool { !stage.isHidden && sprite.contents != nil }
    var passing: Bool { present && (current?.clip == "pass" || current?.clip == "offer") }

    func hide() {
        guard !stage.isHidden else { return }
        fishing?.hide()
        station?.hide()
        stage.isHidden = true
        sprite.removeAllAnimations()
        sprite.contents = nil
        stage.mask = nil
        depth = nil
        last = nil
        current = nil
    }

    private func cropMask(_ full: CGImage) {
        let rect = sprite.frame.insetBy(dx: -1, dy: -1).integral.intersection(stage.bounds)
        guard !rect.isEmpty, let context = CGContext(data: nil, width: Int(rect.width), height: Int(rect.height),
            bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceGray(),
            bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue) else { return }
        let source = CGRect(x: rect.minX, y: stage.bounds.height - rect.maxY,
                            width: rect.width, height: rect.height)
        guard let mask = full.cropping(to: source) else { return }
        context.draw(mask, in: CGRect(origin: .zero, size: rect.size))
        stage.mask?.contents = context.makeImage()
        stage.mask?.frame = rect
        depth = nil
    }

    func show(_ cue: NeighbourCue, at tick: Int, moving: Bool, images: CastArt) {
        if cue.clip == "outside" { hide(); return }
        if moving && current == cue {
            if cue.station != nil && station?.stage.isHidden == true {
                station?.show(cue, at: tick, moving: true, images: images)
            }
            return
        }
        let book = images.motion?.drawing(cue.page) ?? (current?.page == cue.page ? last : nil)
        guard let book, let clip = book.clips[cue.clip] else {
            // If a decode is late keep the previous finished drawing. A
            // missing page at pause must never leave an animated texture.
            if !moving || current?.booking != cue.booking { hide() }
            return
        }
        current = moving ? cue : nil
        last = moving ? book : nil
        stage.isHidden = false
        let lane = cue.booking.site.lane
        stage.zPosition = lane.z + (cue.booking.keeper ? 0 : 0.01)
        if lane.depth != depth {
            depth = lane.depth
            let mask = CALayer()
            mask.frame = stage.bounds
            mask.contents = images.mask(lane.depth)
            stage.mask = mask
        }

        let sheet = book.sheet, height = stage.bounds.height
        func cell(_ frame: NeighbourCue.Frame) -> CGRect { sheet.rect(clip.cells[frame.index % clip.cells.count]) }
        func foot(_ frame: NeighbourCue.Frame) -> CGPoint { CGPoint(x: frame.foot.x, y: height - frame.foot.y) }
        func box(_ frame: NeighbourCue.Frame) -> CGRect {
            let scale = frame.foot.height / 200
            return CGRect(x: 0, y: 0, width: sheet.width * scale, height: sheet.height * scale)
        }
        sprite.removeAllAnimations()
        let sample = cue.frame(at: tick)
        sprite.anchorPoint = sheet.anchor
        sprite.setAffineTransform(CGAffineTransform(scaleX: cue.facing, y: 1))
        sprite.position = foot(sample)
        sprite.bounds = box(sample)
        fishing?.show(cue, at: tick, moving: moving, book: book)
        station?.show(cue, at: tick, moving: moving, images: images)
        guard moving else {
            // Keep the silhouette that crosses this drawing, not a whole
            // street mask. The live atlas and full mask can now be released.
            cropMask(images.mask(lane.depth))
            sprite.contents = images.restingCell(cue.page, book: book, rect: cell(sample))
                ?? RestingScene.copyCell(book.image, rect: cell(sample))
            sprite.contentsRect = CGRect(x: 0, y: 0, width: 1, height: 1)
            return
        }
        sprite.contents = book.image
        sprite.contentsRect = cell(sample)
        guard clip.cells.count > 1 else { return }
        let length = cue.end - cue.start
        let start = sprite.convertTime(CACurrentMediaTime(), from: nil)
        func play(_ key: String, _ values: [NSValue], discrete: Bool = false) {
            let animation = CAKeyframeAnimation(keyPath: key)
            animation.calculationMode = discrete ? .discrete : .linear
            animation.values = values
            animation.beginTime = start
            animation.timeOffset = Double(tick - cue.start) / Double(VillageClock.rate)
            animation.duration = Double(length) / Double(VillageClock.rate)
            animation.isRemovedOnCompletion = false
            animation.fillMode = .forwards
            animation.preferredFrameRateRange = CAFrameRateRange(minimum: 12, maximum: 60, preferred: 30)
            sprite.add(animation, forKey: key)
        }
        let frames = (0..<length).map { cue.frame(at: cue.start + $0) }
        play("contentsRect", frames.map { NSValue(rect: cell($0)) }, discrete: true)
        if cue.clip == "walk" {
            let marks = frames + [cue.frame(at: cue.end)]
            play("position", marks.map { NSValue(point: foot($0)) })
            play("bounds", marks.map { NSValue(rect: box($0)) })
        }
    }
}
