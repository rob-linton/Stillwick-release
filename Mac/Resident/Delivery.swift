import CoreGraphics
import Foundation
import ImageIO

/// An immutable, finite presentation. No view is responsible for a simulation.
struct Delivery: Decodable {
    struct Frame: Decodable {
        let x, y, size, facing: CGFloat
        let cell, rest: Int
    }
    struct Tray: Decodable {
        let x, y, width, height: CGFloat
        let arrives, clears: TimeInterval
    }
    let version, columns, rows, fps: Int
    let width, height, foot: CGFloat
    let tray: Tray
    let frames: [Frame]
    var duration: TimeInterval { Double(frames.count) / Double(fps) }

    var valid: Bool {
        guard version == 1, (1...30).contains(fps), (2...4096).contains(frames.count),
              (1...32).contains(columns), (1...32).contains(rows),
              width > 0, height > 0, foot > 0, foot <= height,
              tray.arrives > 0, tray.clears > tray.arrives, tray.clears < duration else { return false }
        let cells = 0..<(columns * rows)
        return frames.allSatisfy {
            cells.contains($0.cell) && cells.contains($0.rest) && abs($0.facing) == 1 &&
            (0...1584).contains($0.x) && (0...992).contains($0.y) && (1...300).contains($0.size)
        }
    }
}

struct DeliveryArt {
    let route: Delivery
    let atlas, mask, loaves: CGImage

    // Decode the small set of bundled resources off the presenter thread.
    static func load(from bundle: Bundle) -> DeliveryArt? {
        func image(_ name: String) -> CGImage? {
            guard let url = bundle.url(forResource: name, withExtension: "png"),
                  let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
            return CGImageSourceCreateImageAtIndex(source, 0,
                [kCGImageSourceShouldCacheImmediately: true] as CFDictionary)
        }
        guard let url = bundle.url(forResource: "Delivery", withExtension: "json"),
              let bytes = try? Data(contentsOf: url), bytes.count < 512 * 1024,
              let route = try? JSONDecoder().decode(Delivery.self, from: bytes), route.valid,
              let atlas = image("Apprentice"), atlas.width % route.columns == 0, atlas.height % route.rows == 0,
              let mask = image("MarketMask"), mask.width == 1584, mask.height == 992,
              let loaves = image("Loaves") else { return nil }
        return DeliveryArt(route: route, atlas: atlas, mask: mask, loaves: loaves)
    }
}
