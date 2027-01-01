import AppKit
import QuartzCore

/// The trades and the procession share one projection. Core Animation
/// samples a finite clip while each visible actor holds just its own page.
@MainActor
final class StreetFigure {
    typealias Frame = NeighbourCue.Frame
    let stage = CALayer()
    let sprite = CALayer()
    private let pin = FamilyPin()
    private var depth: WalkingPath.Depth?
    private(set) var last: SpriteBook?

    init(_ name: String, size: CGSize) {
        stage.name = name
        stage.isHidden = true
        stage.bounds = CGRect(origin: .zero, size: size)
        stage.addSublayer(sprite)
        sprite.name = name + ".Drawing"
    }

    func hide() {
        guard !stage.isHidden else { return }
        stage.isHidden = true
        sprite.removeAllAnimations()
        sprite.contents = nil
        stage.mask = nil
        depth = nil
        last = nil
        pin.clear()
    }

    private func cropMask(_ full: CGImage, margin: CGFloat) {
        let rect = sprite.frame.insetBy(dx: -margin, dy: -1).integral.intersection(stage.bounds)
        defer { depth = nil }
        guard !rect.isEmpty, let context = CGContext(data: nil, width: Int(rect.width), height: Int(rect.height),
            bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceGray(),
            bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue) else { stage.mask = nil; return }
        let source = CGRect(x: rect.minX, y: stage.bounds.height - rect.maxY, width: rect.width, height: rect.height)
        guard let mask = full.cropping(to: source) else { stage.mask = nil; return }
        context.draw(mask, in: CGRect(origin: .zero, size: rect.size))
        stage.mask?.contents = context.makeImage()
        stage.mask?.frame = rect
    }

    func show(_ book: SpriteBook, named name: String, clip: String, timing: Range<Int>, at tick: Int,
              moving: Bool, images: CastArt, lane: NeighbourSite.Lane, facing: CGFloat,
              ribbon: Int?, frame: (Int) -> Frame) {
        guard let cells = book.clips[clip]?.cells else { hide(); return }
        last = moving ? book : nil
        stage.isHidden = false
        if lane.depth != depth {
            depth = lane.depth
            let mask = CALayer()
            mask.frame = stage.bounds
            mask.contents = images.mask(lane.depth)
            stage.mask = mask
        }
        let sheet = book.sheet, height = stage.bounds.height
        func id(_ pose: Frame) -> Int { cells[pose.index % cells.count] }
        func cell(_ pose: Frame) -> CGRect { sheet.rect(id(pose)) }
        func foot(_ pose: Frame) -> CGPoint { CGPoint(x: pose.foot.x, y: height - pose.foot.y) }
        func box(_ pose: Frame) -> CGRect {
            let scale = pose.foot.height / 200
            return CGRect(x: 0, y: 0, width: sheet.width * scale, height: sheet.height * scale)
        }
        let neck = book.neck ?? images.lapels[name]
        func lapel(_ pose: Frame) -> CGPoint {
            let index = id(pose)
            let at = neck.flatMap { $0.indices.contains(index) ? $0[index] : nil }
                ?? CGPoint(x: sheet.pivot + 2, y: sheet.foot - 137)
            let scale = pose.foot.height / 200
            return CGPoint(x: at.x * scale, y: (sheet.height - at.y) * scale)
        }
        sprite.removeAllAnimations()
        let sample = frame(tick)
        sprite.anchorPoint = sheet.anchor
        sprite.setAffineTransform(CGAffineTransform(scaleX: facing, y: 1))
        sprite.position = foot(sample)
        sprite.bounds = box(sample)
        pin.show(ribbon, on: sprite, at: lapel(sample), scale: sample.foot.height / 200)
        guard moving else {
            // Holding a cropped subimage alone would retain the entire page.
            // An open plan extends beyond the figure's palm. Keep the
            // adjacent paving visible in a held copy of the exchange.
            cropMask(images.mask(lane.depth), margin: clip == "give" ? sample.foot.height * 0.18 : 1)
            sprite.contents = images.restingCell(named: name, book: book, rect: cell(sample))
                ?? RestingScene.copyCell(book.image, rect: cell(sample))
            sprite.contentsRect = CGRect(x: 0, y: 0, width: 1, height: 1)
            return
        }
        sprite.contents = book.image
        sprite.contentsRect = cell(sample)
        guard cells.count > 1 else { return }
        let start = sprite.convertTime(CACurrentMediaTime(), from: nil)
        func play(_ layer: CALayer, _ key: String, _ values: [NSValue], discrete: Bool = false) {
            let animation = CAKeyframeAnimation(keyPath: key)
            animation.calculationMode = discrete ? .discrete : .linear
            animation.values = values
            animation.beginTime = start
            animation.timeOffset = Double(tick - timing.lowerBound) / Double(VillageClock.rate)
            animation.duration = Double(timing.count) / Double(VillageClock.rate)
            animation.isRemovedOnCompletion = false
            animation.fillMode = .forwards
            animation.preferredFrameRateRange = CAFrameRateRange(minimum: 12, maximum: 60, preferred: 30)
            layer.add(animation, forKey: key)
        }
        let frames = timing.map(frame)
        play(sprite, "contentsRect", frames.map { NSValue(rect: cell($0)) }, discrete: true)
        if ribbon != nil, neck != nil || clip == "walk" {
            play(pin.layer, "position", frames.map { NSValue(point: lapel($0)) }, discrete: true)
        }
        if clip == "walk" || clip == "linked" {
            let marks = frames + [frame(timing.upperBound)]
            play(sprite, "position", marks.map { NSValue(point: foot($0)) })
            play(sprite, "bounds", marks.map { NSValue(rect: box($0)) })
        }
    }
}
