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
            let sprites = root.sublayers ?? []
            // A visitor who has not arrived still points at an entire sheet.
            for sprite in sprites where root.isHidden || sprite.isHidden { sprite.contents = nil }
            Self.hold(sprites, images: stage.images)
        }
    }

    /// Props use their entire image. All the cropped parts of a resident
    /// must settle together, even if a single drawing is unreadable.
    static func hold(_ sprites: [CALayer], images: CastArt) {
        let parts = sprites.filter { $0.contentsRect != whole && $0.contents != nil }
        var complete = true
        for part in parts {
            part.contents = copyCell(part.contents!, rect: part.contentsRect, images: images)
            part.contentsRect = whole
            if part.contents == nil { complete = false }
        }
        if !complete {
            for part in parts { part.contents = nil }
        }
    }

    static func copyCell(_ contents: Any, rect: CGRect, images: CastArt? = nil) -> CGImage? {
        guard CFGetTypeID(contents as CFTypeRef) == CGImage.typeID, !rect.isEmpty else { return nil }
        let atlas = contents as! CGImage
        if let cell = images?.restingCell(atlas, rect: rect) { return cell }
        // With motion pages the original PNG may be hundreds of MiB
        // and still compressed. Leave the last movie frame visible.
        guard images?.motion == nil else { return nil }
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
