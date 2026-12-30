import CoreGraphics
import Foundation
import ImageIO

struct SpriteSample: Encodable {
    let cell: Int
    let x, facing: CGFloat
}

/// Both short-form actors share this format. Timing is specified in the
/// atlas, independently of the cadence of the movie and the village clock.
struct SpriteBook {
    struct Clip: Decodable {
        let cells: [Int]
        let fps: Int
    }
    private struct Index: Decodable {
        let clips: [String: Clip]
        let x, y: CGFloat
        let grips: [FishingGrip]?
        let neck, palm: [CGPoint]?
    }

    let sheet: Delivery.Sheet
    let image: CGImage
    let origin: CGPoint
    let clips: [String: Clip]
    let grips: [FishingGrip]?
    let neck, palm: [CGPoint]?

    init?(_ name: String, in bundle: Bundle, requiring clips: Set<String>, lazy: Bool = false) {
        let options = lazy ? [kCGImageSourceShouldCache: false] : [kCGImageSourceShouldCacheImmediately: true]
        guard let url = bundle.url(forResource: name, withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let index = try? JSONDecoder().decode(Index.self, from: data),
              let sheet = try? JSONDecoder().decode(Delivery.Sheet.self, from: data),
              sheet.valid, clips.isSubset(of: index.clips.keys),
              index.clips.values.allSatisfy({ clip in
                  (1...60).contains(clip.fps) && !clip.cells.isEmpty &&
                  clip.cells.allSatisfy { (0..<(sheet.rows * sheet.columns)).contains($0) }
              }),
              name != NeighbourPage.river.name || FishingGrip.valid(index.grips, clips: index.clips),
              let png = bundle.url(forResource: name, withExtension: "png"),
              let source = CGImageSourceCreateWithURL(png as CFURL, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, options as CFDictionary),
              sheet.fits(image) else { return nil }
        self.image = image
        self.sheet = sheet
        self.clips = index.clips
        grips = index.grips
        for offsets in [index.neck, index.palm].compactMap({ $0 }) {
            guard offsets.allSatisfy({ (0...sheet.width).contains($0.x) && (0...sheet.height).contains($0.y) }),
                index.clips.values.allSatisfy({ $0.cells.allSatisfy(offsets.indices.contains) })
            else { return nil }
        }
        neck = index.neck
        palm = index.palm
        origin = CGPoint(x: index.x, y: index.y)
    }

    func sample(_ gesture: Gesture, at tick: Int) -> SpriteSample {
        let offset = max(0, min(tick - gesture.start, gesture.length - 1))
        let clip = clips[gesture.clip]!
        let index = offset * clip.fps / VillageClock.rate % clip.cells.count
        let x = gesture.x == 0 ? origin.x : gesture.x
        return SpriteSample(cell: clip.cells[index],
                            x: x + gesture.distance * CGFloat(offset) / CGFloat(gesture.length),
                            facing: gesture.facing)
    }
}
