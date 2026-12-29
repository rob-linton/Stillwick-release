import AppKit

/// Detach the texture books when the desktop settles. A subimage alone
/// retains the multi-megabyte parent, so copy the handful of held cells.
@MainActor
struct RestingScene {
    let layers: [CALayer]
    private static let whole = CGRect(x: 0, y: 0, width: 1, height: 1)

    init(_ stage: VillageStage) {
        layers = stage.layers
        for root in layers {
            for sprite in root.sublayers ?? [] {
                // A visitor who has not arrived yet still has the default
                // full-sheet rectangle. Release hidden contents first.
                if sprite.isHidden || root.isHidden {
                    sprite.contents = nil
                    continue
                }
                let rect = sprite.contentsRect
                guard rect != Self.whole, let contents = sprite.contents else { continue }
                // A failed copy leaves the painting visible. Never keep a
                // large atlas alive just to hold one unavailable pose.
                sprite.contents = Self.copyCell(contents, rect: rect, images: stage.images)
                sprite.contentsRect = Self.whole
            }
        }
    }

    static func copyCell(_ contents: Any, rect: CGRect, images: CastArt? = nil) -> CGImage? {
        guard CFGetTypeID(contents as CFTypeRef) == CGImage.typeID, !rect.isEmpty else { return nil }
        let atlas = contents as! CGImage
        if let cell = images?.restingCell(atlas, rect: rect) { return cell }
        let w = CGFloat(atlas.width), h = CGFloat(atlas.height)
        let box = CGRect(x: (rect.minX*w).rounded(), y: ((1-rect.maxY)*h).rounded(),
                         width: (rect.width*w).rounded(), height: (rect.height*h).rounded())
        // A fractional last column can end a fraction beyond 1. Check the
        // rounded pixel edges before passing the request to Core Graphics.
        guard !box.isEmpty, CGRect(x: 0, y: 0, width: w, height: h).contains(box),
              let cell = atlas.cropping(to: box) else { return nil }
        let rgb = cell.colorSpace.flatMap { $0.model == .rgb ? $0 : nil } ?? CGColorSpaceCreateDeviceRGB()
        guard let copy = CGContext(data: nil, width: cell.width, height: cell.height,
                                   bitsPerComponent: 8, bytesPerRow: 0, space: rgb,
                                   bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        copy.draw(cell, in: CGRect(origin: .zero, size: box.size))
        return copy.makeImage()
    }
}
