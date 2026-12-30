import AppKit
import CoreText

/// A short tab behind the scroll. Keep the most recent accepted decision
/// legible between entries without animating it or starting another clock.
@MainActor
final class FeedPerformance {
    private static let size = CGSize(width: 288, height: 55)
    private var layer: CALayer?
    private var previous: AIReading?
    private var layout: CGRect?

    static func frame(in bounds: CGRect) -> CGRect? {
        let scroll = VillageScroll.frame(in: bounds)
        let width = (scroll.width * 0.72).rounded()
        guard width >= 242 else { return nil }
        // The parchment ends 13.5% above its transparent lower edge.
        // Tuck the upper part of the tab underneath it.
        let seam = scroll.minY + scroll.height * 0.135
        let scale = width / size.width
        let frame = CGRect(x: scroll.midX - width / 2, y: seam - 34 * scale,
                           width: width, height: size.height * scale).integral
        guard bounds.contains(frame), FeedLayer.frame(in: bounds)?.intersects(frame) != true else { return nil }
        return frame
    }

    static func image(_ duration: String) -> CGImage? {
        guard let pen = FeedDrawing.paper(size) else { return nil }
        let text = NSMutableAttributedString(attributedString: FeedDrawing.ink(
            "LOCAL AI   ·   ", "AvenirNext-DemiBold", 12, FeedDrawing.gold, tracking: 1))
        text.append(FeedDrawing.ink("Last decision  " + duration, "Georgia", 15, FeedDrawing.cream))
        let line = CTLineCreateWithAttributedString(text)
        let width = CTLineGetTypographicBounds(line, nil, nil, nil)
        pen.textPosition = CGPoint(x: (size.width - width) / 2, y: 13)
        CTLineDraw(line, pen)
        return pen.makeImage()
    }

    func update(_ reading: AIReading?, on parent: CALayer) {
        guard let reading, reading.enabled else { remove(); return }
        if reading == previous, layout == parent.bounds, layer == nil || layer?.superlayer === parent { return }
        previous = reading
        layout = parent.bounds
        guard let duration = reading.lastText, let frame = Self.frame(in: parent.bounds),
              let image = Self.image(duration) else {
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
