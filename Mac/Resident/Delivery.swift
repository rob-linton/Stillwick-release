import CoreGraphics
import Foundation
import ImageIO

/// Each frame gives the ground anchor and separate tracks for the shoes,
/// waist, hair and head. The two legs share one sheet of drawings.
struct Delivery: Decodable {
    struct Sheet: Decodable {
        let columns, rows: Int
        let width, height, pivot, foot: CGFloat

        var valid: Bool {
            (1...96).contains(columns) && (1...96).contains(rows) &&
            width > 0 && height > 0 && pivot > 0 && pivot < width && foot > 0 && foot <= height
        }

        func fits(_ image: CGImage) -> Bool {
            image.width % columns == 0 && image.height % rows == 0
        }
    }

    struct Pose: Codable {
        let x, y, size, facing: CGFloat
        let cell, rest: Int
        let restX, restY, angle: CGFloat?

        var hasRestAnchor: Bool {
            guard let restX, let restY else { return false }
            return (0...1584).contains(restX) && (0...992).contains(restY)
        }

        func valid(in sheet: Sheet) -> Bool {
            let cells = 0..<(sheet.columns * sheet.rows)
            return cells.contains(cell) && cells.contains(rest) && abs(facing) == 1 &&
                (0...1584).contains(x) && (0...992).contains(y) && (1...300).contains(size)
        }
    }

    struct Frame: Codable {
        let x, y, size, facing: CGFloat
        let torso, hair, head, far, near: Pose
    }

    struct Tray: Decodable {
        let x, y, width, height: CGFloat
        let arrives, clears: TimeInterval
    }

    struct Bridge: Decodable {
        let enter, leave: TimeInterval
    }

    let version, columns, rows, fps: Int
    let width, height, pivot, foot: CGFloat
    var body: Sheet { Sheet(columns: columns, rows: rows, width: width, height: height, pivot: pivot, foot: foot) }
    let legs, hair, heads: Sheet
    let tray: Tray
    let bridge: Bridge
    let frames: [Frame]
    var duration: TimeInterval { Double(frames.count) / Double(fps) }

    var valid: Bool {
        guard version == 4, (1...60).contains(fps), (2...7200).contains(frames.count),
              body.valid, legs.valid, hair.valid, heads.valid,
              bridge.enter > 0, bridge.enter < bridge.leave, bridge.leave < duration,
              tray.arrives > 0, tray.clears > tray.arrives, tray.clears < duration else { return false }
        return frames.allSatisfy { frame in
            abs(frame.facing) == 1 && (1...300).contains(frame.size) &&
            (0...1584).contains(frame.x) && (0...992).contains(frame.y) &&
            frame.torso.valid(in: body) && frame.torso.hasRestAnchor &&
            frame.hair.valid(in: hair) && frame.hair.hasRestAnchor &&
            frame.hair.facing == 1 && frame.hair.angle != nil &&
            frame.head.valid(in: heads) && frame.head.hasRestAnchor && frame.head.angle != nil &&
            frame.near.valid(in: legs) && frame.far.valid(in: legs)
        }
    }
}

struct DeliveryArt {
    let route: Delivery
    let atlas, hair, head, steps, mask, bridgeMask, loaves, stair: CGImage

    // Decode bundled resources once off the presenter thread.
    static func load(from bundle: Bundle, lazySheets: Bool = false) -> DeliveryArt? {
        func image(_ name: String) -> CGImage? {
            // ImageIO finishes a decode already in progress. Stop before
            // starting the next sheet when the final view has gone away.
            guard !Task.isCancelled, let url = bundle.url(forResource: name, withExtension: "png"),
                  let source = CGImageSourceCreateWithURL(url as CFURL, nil),
                  !Task.isCancelled else { return nil }
            let deferDecode = lazySheets && ["Apprentice", "Steps", "Head", "Hair"].contains(name)
            let options = deferDecode ? [kCGImageSourceShouldCache: false] : [kCGImageSourceShouldCacheImmediately: true]
            return CGImageSourceCreateImageAtIndex(source, 0, options as CFDictionary)
        }
        guard !Task.isCancelled, let url = bundle.url(forResource: "Delivery", withExtension: "json"),
              let bytes = try? Data(contentsOf: url), bytes.count <= 5 * 1024 * 1024,
              let route = try? JSONDecoder().decode(Delivery.self, from: bytes), route.valid,
              let atlas = image("Apprentice"), route.body.fits(atlas),
              let hair = image("Hair"), route.hair.fits(hair),
              let head = image("Head"), route.heads.fits(head),
              let steps = image("Steps"), route.legs.fits(steps),
              let mask = image("MarketMask"), mask.width == 1584, mask.height == 992,
              let bridge = image("BridgeMask"), bridge.width == mask.width, bridge.height == mask.height,
              let loaves = image("Loaves"), let stair = image("StepsStone"), !Task.isCancelled else { return nil }
        return DeliveryArt(route: route, atlas: atlas, hair: hair, head: head, steps: steps, mask: mask,
                           bridgeMask: bridge, loaves: loaves, stair: stair)
    }
}
