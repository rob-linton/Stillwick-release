import CoreGraphics
import Foundation
import ImageIO

/// A movement only needs the source drawings it can actually show.
struct MotionKey: Hashable {
    let action: Activity
    let panel: StreetPanel
    let first: Int

    var folder: String { "\(action.rawValue)-\(panel.rawValue)-\(first)" }
}

struct MotionAtlas {
    struct Sheet {
        let image: CGImage
        let rects: [Int: CGRect]
        let drawing: Delivery.Sheet
    }
    let key: MotionKey
    private let sheets: [ObjectIdentifier: Sheet]

    init?(root: URL, key: MotionKey, art: DeliveryArt) {
        let url = root.appendingPathComponent(key.folder, isDirectory: true)
        var sheets = [ObjectIdentifier: Sheet]()
        let route = art.route
        for (name, original, grid) in [("Apprentice", art.atlas, route.body), ("Steps", art.steps, route.legs),
                                      ("Hair", art.hair, route.hair), ("Head", art.head, route.heads)] {
            guard let sheet = Self.read(url, name: name, original: original, grid: grid, trimmed: true) else { return nil }
            sheets[ObjectIdentifier(original)] = sheet
        }
        self.sheets = sheets
        self.key = key
    }

    static func read(_ url: URL, name: String, original: CGImage, grid: Delivery.Sheet, trimmed: Bool = false) -> Sheet? {
        guard !Task.isCancelled, let data = try? Data(contentsOf: url.appendingPathComponent(name + ".json")),
              data.count < 100_000, let map = try? JSONDecoder().decode(MotionLayout.self, from: data),
              trimmed || map.margins == nil,
              (1...96).contains(map.rows), (1...96).contains(map.columns), !map.cells.isEmpty,
              map.cells.count <= map.rows * map.columns,
              map.cells.count > (map.rows - 1) * map.columns else { return nil }
        let gridSize = grid.columns * grid.rows
        let width = original.width / grid.columns, height = original.height / grid.rows
        guard let revised = map.drawing(grid, width: width, height: height) else { return nil }
        let edge = map.margins ?? .zero
        var rects: [Int: CGRect] = [:]
        for (slot, id) in map.cells.enumerated() {
            guard (0..<gridSize).contains(id), slot == 0 || id > map.cells[slot - 1] else { return nil }
            rects[id] = revised.rect(slot)
        }
        let png = url.appendingPathComponent(name + ".png")
        guard !Task.isCancelled, let source = CGImageSourceCreateWithURL(png as CFURL, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              properties[kCGImagePropertyPixelWidth] as? Int == (width - edge.left - edge.right) * map.columns,
              properties[kCGImagePropertyPixelHeight] as? Int == (height - edge.top - edge.bottom) * map.rows,
              let image = CGImageSourceCreateImageAtIndex(source, 0,
                  [kCGImageSourceShouldCacheImmediately: true] as CFDictionary) else { return nil }
        return Sheet(image: image, rects: rects, drawing: revised)
    }

    subscript(_ image: CGImage) -> Sheet? { sheets[ObjectIdentifier(image)] }

    func covers(_ run: WalkingPath.Run, art: DeliveryArt) -> Bool {
        guard let torso = self[art.atlas], let legs = self[art.steps], let hair = self[art.hair],
              let head = self[art.head] else { return false }
        return run.frames.allSatisfy {
            torso.rects[$0.torso.cell] != nil && legs.rects[$0.near.cell] != nil &&
            legs.rects[$0.far.cell] != nil && hair.rects[$0.hair.cell] != nil && head.rects[$0.head.cell] != nil
        }
    }
}
