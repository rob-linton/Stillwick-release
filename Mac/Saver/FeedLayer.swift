import AppKit

/// The full saver's existing host callback offers the latest recorded
/// event. A burst can occupy one strip only. Leave a quiet interval and
/// never queue old news to play after the village has gone to bed.
@MainActor
final class FeedLayer {
    static let lifetime = 8
    static let spacing = 13
    private let performance = FeedPerformance()
    private var layer: CALayer?
    private var began: Int?
    private var last: Int?
    var hasTiming: Bool { performance.visible }
    var hasEntry: Bool { layer?.superlayer != nil }

    static func frame(in bounds: CGRect) -> CGRect? {
        let scroll = VillageScroll.frame(in: bounds)
        let margin = scroll.minX - bounds.minX
        let right = bounds.maxX - margin
        let room = right - scroll.maxX - margin
        let beside = room >= 336
        let width = min(max(scroll.width * 1.1, 385), 544, beside ? room : bounds.width - 2 * margin)
        let height = (width * FeedDrawing.size.height / FeedDrawing.size.width).rounded()
        let top = beside ? scroll.maxY : scroll.minY - margin - (scroll.width * 0.12).rounded()
        let rect = CGRect(x: right - width, y: top - height, width: width, height: height).integral
        guard width >= 336, rect.minY > bounds.minY + bounds.height * 0.58 else { return nil }
        return rect
    }

    func update(_ entry: Bulletin?, at tick: Int, reading: AIReading? = nil,
                besideScroll: Bool = true, on parent: CALayer) {
        performance.update(reading, besideScroll: besideScroll, on: parent)
        let rate = VillageClock.rate
        if let began {
            if tick - began >= rate * Self.lifetime { dismiss() }
            if tick - began < rate * Self.spacing { return }
        }
        guard let entry, last != entry.tick, (0..<(rate * 3)).contains(tick - entry.tick),
              let frame = Self.frame(in: parent.bounds), let image = FeedDrawing.image(entry) else { return }
        let ink = CALayer()
        ink.name = "Stillwick.LiveJournal"
        ink.zPosition = 21
        ink.frame = frame
        ink.contents = image
        ink.opacity = 0
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        parent.addSublayer(ink)
        ink.add(Self.appearance(reduced: NSWorkspace.shared.accessibilityDisplayShouldReduceMotion),
                forKey: "read")
        CATransaction.commit()
        layer = ink
        began = tick
        last = entry.tick
    }

    static func appearance(reduced: Bool) -> CAAnimationGroup {
        let fade = CAKeyframeAnimation(keyPath: "opacity")
        fade.values = [0, 1, 1, 0]
        fade.keyTimes = [0, 0.12, 0.81, 1]
        fade.duration = Double(lifetime)
        let show = CAAnimationGroup()
        show.animations = [fade]
        if !reduced {
            let rise = CAKeyframeAnimation(keyPath: "transform.translation.y")
            rise.values = [-10, 0, 0, 6]
            rise.keyTimes = fade.keyTimes
            rise.duration = fade.duration
            rise.timingFunctions = [.init(name: .easeOut), .init(name: .linear), .init(name: .easeIn)]
            show.animations?.append(rise)
        }
        show.duration = fade.duration
        return show
    }

    private func dismiss() {
        layer?.removeFromSuperlayer()
        layer = nil
    }

    func remove() {
        performance.remove()
        dismiss()
        began = nil
        last = nil
    }
}
