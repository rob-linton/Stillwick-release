import AppKit

/// Detach the texture books when the desktop settles. A subimage alone
/// retains the multi-megabyte parent, so copy the handful of held cells.
@MainActor
struct RestingScene {
    let layers: [CALayer]

    init(_ stage: VillageStage) {
        layers = stage.layers
        for root in layers {
            for sprite in root.sublayers ?? [] {
                let rect = sprite.contentsRect
                guard rect.width < 1, let contents = sprite.contents else { continue }
                if sprite.isHidden || root.isHidden { sprite.contents = nil; continue }
                let atlas = contents as! CGImage
                let w = CGFloat(atlas.width), h = CGFloat(atlas.height)
                let box = CGRect(x: (rect.minX*w).rounded(), y: ((1-rect.maxY)*h).rounded(),
                                 width: (rect.width*w).rounded(), height: (rect.height*h).rounded())
                guard let cell = atlas.cropping(to: box),
                      let copy = CGContext(data: nil, width: cell.width, height: cell.height,
                         bitsPerComponent: 8, bytesPerRow: 0, space: cell.colorSpace ?? CGColorSpaceCreateDeviceRGB(),
                         bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { continue }
                copy.draw(cell, in: CGRect(origin: .zero, size: box.size))
                sprite.contents = copy.makeImage()
                sprite.contentsRect = CGRect(x: 0, y: 0, width: 1, height: 1)
            }
        }
    }
}
