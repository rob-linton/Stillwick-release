import AppKit

/// A stationary instrument beneath the scroll or at the top of the
/// leftmost street. Repaint only when a measurement or layout changes.
@MainActor
final class FeedPerformance {
    private static func size(attached: Bool, activity: Bool) -> CGSize {
        let visible = 120 + (activity ? FeedGauge.activityHeight : 0)
        return CGSize(width: 300, height: visible + (attached ? 21 : 6))
    }
    private let sweep = FeedSweep()
    private var trace = FeedGPUTrace()
    private var layer: CALayer?
    private var previous: AIReading?
    private var layout: CGRect?
    private var attached = true
    var visible: Bool { layer?.superlayer != nil }

    static func frame(in bounds: CGRect, besideScroll: Bool = true, activity: Bool = false) -> CGRect? {
        let size = size(attached: besideScroll, activity: activity)
        let scroll = VillageScroll.frame(in: bounds)
        // On short screens keep room for both journal rows below the
        // parchment. Live and idle model states share the same footprint.
        let ideal = (scroll.width * 0.75).rounded()
        let width = besideScroll ? min(ideal, max(252, floor(bounds.height * (activity ? 0.32 : 0.34)))) : ideal
        guard width >= 252 else { return nil }
        // The parchment ends 13.5% above its transparent lower edge.
        // Tuck the upper part of the tab underneath it.
        let seam = scroll.minY + scroll.height * 0.135
        let scale = width / size.width
        let height = size.height * scale
        let frame = CGRect(x: besideScroll ? scroll.midX - width / 2 : scroll.minX,
                           y: besideScroll ? seam - (size.height - 21) * scale : scroll.maxY - height,
                           width: width, height: height).integral
        guard bounds.contains(frame) else { return nil }
        return frame
    }

    static func image(_ reading: AIReading, besideScroll: Bool = true, trace: FeedGPUTrace = .init(),
                      movingParts: Bool = true) -> CGImage? {
        let design = size(attached: besideScroll, activity: reading.cognition != nil)
        guard reading.enabled, let pen = FeedDrawing.paper(design) else { return nil }
        FeedGauge.draw(reading, trace: trace, movingParts: movingParts, in: pen)
        return pen.makeImage()
    }

    func update(_ reading: AIReading?, besideScroll: Bool, on parent: CALayer) {
        guard let reading, reading.enabled else { remove(); return }
        if reading == previous, layout == parent.bounds, attached == besideScroll,
           layer == nil || layer?.superlayer === parent { return }
        let animate = layer?.superlayer === parent && layout == parent.bounds && attached == besideScroll
        trace.receive(reading.gpu)
        previous = reading
        attached = besideScroll
        layout = parent.bounds
        let activity = reading.cognition != nil
        guard let frame = Self.frame(in: parent.bounds, besideScroll: besideScroll, activity: activity),
              let image = Self.image(reading, besideScroll: besideScroll, trace: trace, movingParts: false) else {
            sweep.remove()
            layer?.removeFromSuperlayer()
            layer = nil
            return
        }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        let tab = layer ?? CALayer()
        tab.name = "Stillwick.LastDecision"
        tab.zPosition = 20.5
        tab.frame = frame
        tab.contents = image
        sweep.show(trace.dialPosition(for: reading.gpu), on: tab,
                   design: Self.size(attached: besideScroll, activity: activity), animate: animate)
        if tab.superlayer !== parent { parent.addSublayer(tab) }
        CATransaction.commit()
        layer = tab
    }

    func remove() {
        sweep.remove()
        layer?.removeFromSuperlayer()
        layer = nil
        previous = nil
        trace = FeedGPUTrace()
        layout = nil
    }
}
