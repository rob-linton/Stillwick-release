import AppKit
import ImageIO

/// Reuse the installed paintings and costume books. Decode only when the
/// journal is opened or the watched season changes. Hold no video player.
enum JournalArt {
    static func panorama(_ season: VillageSeason, bundle: Bundle) -> CGImage? {
        func thumbnail(_ name: String, _ kind: String) -> CGImage? {
            guard let file = bundle.url(forResource: name, withExtension: kind),
                  let source = CGImageSourceCreateWithURL(file as CFURL, nil) else { return nil }
            return CGImageSourceCreateThumbnailAtIndex(source, 0, [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceThumbnailMaxPixelSize: 2048,
                kCGImageSourceShouldCacheImmediately: true
            ] as CFDictionary)
        }
        guard let street = thumbnail(StreetPanel.market.poster, "jpg") else { return nil }
        let height = street.width / 4
        guard let context = context(street.width, height) else { return nil }
        let y = CGFloat(height-street.height) * 0.72
        let rect = CGRect(x: 0, y: y, width: CGFloat(street.width), height: CGFloat(street.height))
        context.draw(street, in: rect)
        let plate = "Season-\(StreetPanel.market.rawValue)-\(season.rawValue)"
        if let overlay = thumbnail(plate, "png") { context.draw(overlay, in: rect) }
        return context.makeImage()
    }

    /// Sheet metadata uses drawing points. Compute the standing pose in
    /// actual atlas pixels, then copy the portrait so the sheet can go away.
    static func portrait(_ person: Villager, day: Int, bundle: Bundle) -> CGImage? {
        let sheet = FamilyPage(person, on: day, occasion: .visit, index: 0).name
        guard let book = SpriteBook(sheet, in: bundle, requiring: ["stand"], lazy: true),
              let cell = book.clips["stand"]?.cells.first, !Task.isCancelled else { return nil }
        let columns = book.sheet.columns
        let width = book.image.width / columns, height = book.image.height / book.sheet.rows
        let frame = CGRect(x: cell % columns * width, y: cell / columns * height,
                           width: width, height: height * 2 / 3)
        guard let clip = book.image.cropping(to: frame), let context = context(clip.width, clip.height) else { return nil }
        context.draw(clip, in: CGRect(origin: .zero, size: frame.size))
        return context.makeImage()
    }

    private static func context(_ width: Int, _ height: Int) -> CGContext? {
        CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                  space: CGColorSpace(name: CGColorSpace.sRGB)!,
                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
    }
}
