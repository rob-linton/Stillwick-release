import AppKit

/// Each appointment has up to two small painted objects. A keepsake
/// changes hands once, on the same tick as the two open palms meet.
@MainActor
final class FamilyProps {
    private let venue = CALayer(), parcel = CALayer()
    private let setting = CALayer(), gift = CALayer()
    private var event: Int?
    private var contact: Int?
    var layers: [CALayer] { [venue, parcel] }

    init() {
        venue.name = "Stillwick.Gathering"
        parcel.name = "Stillwick.Heirloom"
        venue.addSublayer(setting)
        parcel.addSublayer(gift)
        setting.anchorPoint = CGPoint(x: 0.5, y: 0)
        hide()
    }

    func hide() {
        venue.isHidden = true
        setting.contents = nil
        setting.removeAllAnimations()
        event = nil
        clearHand()
    }

    private func clearHand() {
        parcel.isHidden = true
        gift.removeAllAnimations()
        gift.contents = nil
        contact = nil
    }

    func show(_ march: FamilyMarch, at tick: Int, moving: Bool, books: [Int: SpriteBook]) {
        let scene = march.scene, lane = march.lane, origin = lane.counter
        guard !books.isEmpty else { hide(); return }
        func animate(_ layer: CALayer, _ key: String, _ values: [Any], _ span: Range<Int>, discrete: Bool = false) {
            guard moving else { return }
            let animation = CAKeyframeAnimation(keyPath: key)
            animation.calculationMode = discrete ? .discrete : .linear
            animation.values = values
            animation.beginTime = layer.convertTime(CACurrentMediaTime(), from: nil)
            animation.timeOffset = Double(tick - span.lowerBound) / Double(VillageClock.rate)
            animation.duration = Double(span.count) / Double(VillageClock.rate)
            animation.preferredFrameRateRange = CAFrameRateRange(minimum: 12, maximum: 30, preferred: 24)
            animation.isRemovedOnCompletion = false
            animation.fillMode = .forwards
            layer.add(animation, forKey: key)
        }
        let ground = StreetJourney.size(for: scene.panel).height
        if event != scene.start || !moving {
            event = moving ? scene.start : nil
            if let ink = FamilyInk.setting(scene.occasion) {
                venue.isHidden = false
                venue.zPosition = lane.z - 0.01
                setting.removeAllAnimations()
                setting.contents = ink.image()
                setting.position = CGPoint(x: origin.x, y: ground-origin.y)
                setting.bounds = ink.bounds(height: origin.height)
            }
        }
        // A teacher holds the page for the duration of a lesson. Only
        // exchanges between two adults actually change hands.
        let pair = march.tracks.count > 1
        let tutor = scene.occasion == .lesson && pair
        let tribute = scene.occasion == .succession || scene.occasion == .retirement
        let sender = tutor || (pair && tribute) ? 1 : 0
        let recipient = 1 - sender
        guard let ink = FamilyInk.gift(scene), let book = books[sender] else { clearHand(); return }
        let cue = march.cue(march.tracks[sender], at: tick)
        guard cue.clip == "give" || cue.clip == "pass" else { clearHand(); return }
        if moving, contact == cue.start { return }
        let handoff = pair && !tutor && march.tracks.prefix(2).allSatisfy { $0.stop.height >= origin.height * 0.9 }
        if handoff && books[recipient] == nil { clearHand(); return }
        contact = moving ? cue.start : nil
        parcel.isHidden = false
        parcel.zPosition = lane.z + 0.01
        gift.removeAllAnimations()
        gift.bounds = ink.bounds(height: origin.height * 0.78)
        gift.contents = ink.image()
        let range = cue.start..<cue.end
        func palm(_ index: Int, _ book: SpriteBook, _ time: Int) -> CGPoint {
            let track = march.tracks[index]
            let action = index == sender ? cue : march.cue(track, at: time)
            let frame = action.frame(track, at: time).index
            let cell = book.clips[action.clip]!.cells[frame]
            let palm = book.palm?[cell]
            let t = CGFloat(frame)/23
            let reach = min(1, max(0, min(t, 1-t) * 2.5))
            let x = palm.map { $0.x - book.sheet.pivot } ?? (10 + 34*reach)
            let y = palm.map { book.sheet.foot - $0.y } ?? (89 + 13*reach)
            let scale = track.stop.height / 200
            let facing = lane.approach * (action.returning ? -1 : 1)
            return CGPoint(x: track.stop.x + facing * x * scale,
                           y: ground - track.stop.y + (y + 6) * scale)
        }
        func hand(_ time: Int) -> CGPoint {
            guard handoff, let other = books[recipient] else { return palm(sender, book, time) }
            let offset = time - scene.start - NeighbourShift.midpoint
            if offset <= -4 { return palm(sender, book, time) }
            if offset >= 4 { return palm(recipient, other, time) }
            let a = palm(sender, book, time), b = palm(recipient, other, time)
            let u = CGFloat(offset+4)/8
            return CGPoint(x: a.x+(b.x-a.x)*u, y: a.y+(b.y-a.y)*u)
        }
        func opacity(_ time: Int) -> Float {
            min(1, Float(min(time-cue.start, cue.end-time)) / 9)
        }
        gift.position = hand(tick)
        gift.opacity = opacity(tick)
        if moving {
            animate(gift, "position", range.map { NSValue(point: hand($0)) }, range, discrete: true)
            animate(gift, "opacity", range.map(opacity) + [0], range)
        }
    }
}
