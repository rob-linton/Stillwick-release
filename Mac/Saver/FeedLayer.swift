import AppKit

/// The meter and both entries use one column. Their original artwork has
/// a three-point transparent rim in addition to the space between panels.
@MainActor
final class FeedLayer {
    private let performance = FeedPerformance()
    private let stack = FeedStack()
    var hasTiming: Bool { performance.visible }
    var hasEntry: Bool { stack.visible }
    func removeMeter() { performance.remove() }
    func removeEntries() { stack.remove() }

    private static func spacing(_ width: CGFloat) -> CGFloat {
        max(8, (width * 0.032).rounded())
    }

    static func frame(in bounds: CGRect, besideScroll: Bool = true, hasMeter: Bool = true,
                      activity: Bool = false) -> CGRect? {
        let scroll = VillageScroll.frame(in: bounds)
        let meter = FeedPerformance.frame(in: bounds, besideScroll: besideScroll, activity: activity)
        let width = meter?.width ?? scroll.width
        let x = meter?.minX ?? scroll.minX
        let top: CGFloat
        if let meter, hasMeter { top = meter.minY - spacing(width) }
        else if besideScroll { top = scroll.minY - spacing(width) }
        else { top = scroll.maxY }
        let height = (width * FeedDrawing.size.height / FeedDrawing.size.width).rounded()
        let rect = CGRect(x: x, y: top - height, width: width, height: height).integral
        guard width >= 252, bounds.contains(rect), rect.minY >= bounds.minY + 0.36 * bounds.height else { return nil }
        return rect
    }

    static func lowerFrame(below top: CGRect, in bounds: CGRect) -> CGRect? {
        let next = top.offsetBy(dx: 0, dy: -top.height - spacing(top.width))
        // A compact 768-point display can still keep two rows under the
        // expanded meter without covering the lower third of the street.
        let clearance = bounds.height < 850 ? 1.0 / 3 : 0.36
        guard bounds.contains(next), next.minY >= bounds.minY + clearance * bounds.height else { return nil }
        return next
    }

    func update(_ entries: [FeedChange], at tick: Int, reading: AIReading? = nil,
                besideScroll: Bool = true, on parent: CALayer) {
        performance.update(reading, besideScroll: besideScroll, on: parent)
        guard let newest = entries.last, newest.tick <= tick,
              let top = Self.frame(in: parent.bounds, besideScroll: besideScroll, hasMeter: hasTiming,
                                   activity: hasTiming && reading?.cognition != nil)
        else { stack.remove(); return }
        let lower = entries.count > 1 ? Self.lowerFrame(below: top, in: parent.bounds) : nil
        stack.show(newest, previous: lower == nil ? nil : entries[entries.count - 2],
                   top: top, bottom: lower, on: parent)
    }

    func remove() {
        performance.remove()
        stack.remove()
    }
}
