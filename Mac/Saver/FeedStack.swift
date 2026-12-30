import AppKit

/// Keep the two most recent recorded entries on glass. Only a new arrival
/// moves the artwork. Startup, catch-up and geometry changes settle directly.
@MainActor
final class FeedStack {
    private struct Card {
        let entry: FeedChange
        let layer: CALayer

        init?(_ entry: FeedChange) {
            guard let image = FeedDrawing.image(entry) else { return nil }
            self.entry = entry
            layer = CALayer()
            layer.name = "Stillwick.JournalEntry"
            layer.contents = image
        }
    }

    private let clip = CALayer()
    private var first: Card?
    private var second: Card?
    var visible: Bool { clip.superlayer != nil }

    init() {
        clip.name = "Stillwick.LiveJournal"
        clip.zPosition = 21
        clip.masksToBounds = true
    }

    func show(_ newest: FeedChange, previous: FeedChange?, top: CGRect, bottom: CGRect?, on parent: CALayer) {
        let area = bottom.map { top.union($0) } ?? top
        if clip.superlayer === parent, clip.frame == area, first?.entry == newest, second?.entry == previous { return }
        func card(_ entry: FeedChange) -> Card? {
            if first?.entry == entry { return first }
            if second?.entry == entry { return second }
            return Card(entry)
        }
        guard let next = card(newest) else { return }
        let older = previous.flatMap(card)
        let slide = clip.superlayer === parent && first != nil && previous == first?.entry &&
            newest.tick > (previous?.tick ?? newest.tick) && clip.frame.width == area.width &&
            !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }
        clip.frame = area
        if clip.superlayer !== parent { parent.addSublayer(clip) }
        clip.sublayers = [next.layer, older?.layer].compactMap { $0 }
        next.layer.frame = top.offsetBy(dx: -area.minX, dy: -area.minY)
        if let bottom, let older {
            older.layer.frame = bottom.offsetBy(dx: -area.minX, dy: -area.minY)
            if slide {
                let step = top.minY - bottom.minY
                // The departing card rides just beneath the retained one until
                // it has cleared the clip. All three move by exactly one row.
                if let departing = second?.layer {
                    departing.frame = older.layer.bounds.offsetBy(dx: 0, dy: -step)
                    older.layer.addSublayer(departing)
                    CATransaction.setCompletionBlock { departing.removeFromSuperlayer() }
                }
                let movement = CABasicAnimation(keyPath: "transform.translation.y")
                movement.fromValue = step
                movement.toValue = 0
                movement.duration = 0.48
                movement.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                next.layer.add(movement, forKey: "advance")
                older.layer.add(movement, forKey: "advance")
            }
        }
        first = next
        second = older
    }

    func remove() {
        guard visible else { return }
        clip.removeFromSuperlayer()
        clip.sublayers = nil
        first = nil
        second = nil
    }
}
