import AppKit

/// A stationary instrument beneath the scroll or at the top of a
/// neighbouring street. Repaint only when a measurement or layout changes.
@MainActor
final class FeedPerformance {
    private static let size = CGSize(width: 300, height: 88)
    private static let separate = CGSize(width: 300, height: 73)
    private var layer: CALayer?
    private var previous: AIReading?
    private var layout: CGRect?
    private var attached = true
    var visible: Bool { layer?.superlayer != nil }

    static func frame(in bounds: CGRect, besideScroll: Bool = true) -> CGRect? {
        let scroll = VillageScroll.frame(in: bounds)
        let width = (scroll.width * 0.75).rounded()
        guard width >= 252 else { return nil }
        // The parchment ends 13.5% above its transparent lower edge.
        // Tuck the upper part of the tab underneath it.
        let seam = scroll.minY + scroll.height * 0.135
        let scale = width / size.width
        let height = (besideScroll ? size.height : separate.height) * scale
        let frame = CGRect(x: besideScroll ? scroll.midX - width / 2 : scroll.minX,
                           y: besideScroll ? seam - 67 * scale : scroll.maxY - height,
                           width: width, height: height).integral
        guard bounds.contains(frame), FeedLayer.frame(in: bounds)?.intersects(frame) != true else { return nil }
        return frame
    }

    static func image(_ reading: AIReading, besideScroll: Bool = true) -> CGImage? {
        guard reading.enabled, let pen = FeedDrawing.paper(besideScroll ? size : separate) else { return nil }
        FeedGauge.draw(reading, in: pen)
        return pen.makeImage()
    }

    func update(_ reading: AIReading?, besideScroll: Bool, on parent: CALayer) {
        guard let reading, reading.enabled else { remove(); return }
        if reading == previous, layout == parent.bounds, attached == besideScroll,
           layer == nil || layer?.superlayer === parent { return }
        previous = reading
        attached = besideScroll
        layout = parent.bounds
        guard let frame = Self.frame(in: parent.bounds, besideScroll: besideScroll),
              let image = Self.image(reading, besideScroll: besideScroll) else {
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
        if tab.superlayer !== parent { parent.addSublayer(tab) }
        CATransaction.commit()
        layer = tab
    }

    func remove() {
        layer?.removeFromSuperlayer()
        layer = nil
        previous = nil
        layout = nil
    }
}
