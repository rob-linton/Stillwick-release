import AppKit
import ImageIO

/// A single screen-space drawing on the first street. It stays above dusk
/// and outside the aspect-filled film's coordinate system.
@MainActor
final class VillageScroll {
    private var layer: CALayer?

    static func frame(in bounds: CGRect) -> CGRect {
        let short = min(bounds.width, bounds.height)
        let inset = (short * 0.019).rounded()
        let width = min(544, max(400, short * 0.41), bounds.width * 0.68, bounds.height * 0.55)
        let height = floor(width / 2)
        return CGRect(x: bounds.minX + inset, y: bounds.maxY - inset - height,
                      width: height * 2, height: height)
    }

    static func image(in bundle: Bundle) -> CGImage? {
        guard let url = bundle.url(forResource: "VillageScroll", withExtension: "png"),
              let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        return CGImageSourceCreateImageAtIndex(source, 0, nil)
    }

    func place(on parent: CALayer, bundle: Bundle) {
        let frame = Self.frame(in: parent.bounds)
        if let layer, layer.superlayer === parent, layer.frame == frame { return }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }
        if layer == nil {
            let paper = CALayer()
            paper.name = "Stillwick.VillageScroll"
            paper.zPosition = 21
            paper.contents = Self.image(in: bundle)
            layer = paper
        }
        guard let layer else { return }
        layer.frame = frame
        if layer.superlayer !== parent { parent.addSublayer(layer) }
    }

    func remove() {
        layer?.removeFromSuperlayer()
        layer = nil
    }
}
