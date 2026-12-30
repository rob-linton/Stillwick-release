import CoreGraphics
import Foundation
import ImageIO

/// The two bundles share a single build of their resting drawings. No source
/// artwork is rewritten. Discard the full temporary bitmap after each book.
@main
enum PackPoses {
    enum Failure: Error { case invalid(String) }

    static func main() throws {
        let root = URL(fileURLWithPath: CommandLine.arguments[1])
        let route = try JSONDecoder().decode(Delivery.self, from: Data(contentsOf:
            root.appendingPathComponent("Delivery.json")))
        guard route.valid else { throw Failure.invalid("Delivery") }
        var books = [String: PoseBook]()
        var payload = Data()
        func add(_ name: String, _ sheet: Delivery.Sheet, _ indices: Set<Int>) throws {
            books[name] = try autoreleasepool {
                try pack(root.appendingPathComponent(name + ".png"), sheet, indices, into: &payload)
            }
        }
        try add("Apprentice", route.body, Set(route.frames.map { $0.torso.rest }))
        try add("Steps", route.legs, Set(route.frames.flatMap { [$0.near.rest, $0.far.rest] }))
        try add("Head", route.heads, Set(route.frames.map { $0.head.rest }))
        try add("Hair", route.hair, Set(route.frames.map { $0.hair.rest }))
        let neighbours = try FileManager.default.contentsOfDirectory(atPath: root.path)
            .filter { ($0.hasPrefix("Neighbour-") || $0.hasPrefix("Family-") || $0.hasPrefix("Successor-")) && $0.hasSuffix(".json") }
            .map { String($0.dropLast(5)) }.sorted()
        for actor in ["Smith", "Calico"] + neighbours {
            let json = try Data(contentsOf: root.appendingPathComponent(actor + ".json"))
            let sheet = try JSONDecoder().decode(Delivery.Sheet.self, from: json)
            guard sheet.valid else { throw Failure.invalid(actor) }
            // The shorter actions hold their current drawing on any tick.
            try add(actor, sheet, Set(0..<(sheet.columns * sheet.rows)))
        }
        let encoder = PropertyListEncoder()
        encoder.outputFormat = .binary
        let data = try encoder.encode(books)
        let url = URL(fileURLWithPath: CommandLine.arguments[2])
        try data.write(to: url)
        try payload.write(to: url.deletingPathExtension().appendingPathExtension("cells"))
        print("Packed", books.values.reduce(0) { $0 + $1.cells.count }, "resting cells in",
              data.count + payload.count, "bytes")
    }

    private static func pack(_ url: URL, _ sheet: Delivery.Sheet, _ indices: Set<Int>,
                             into payload: inout Data) throws -> PoseBook {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, [kCGImageSourceShouldCache: false] as CFDictionary),
              sheet.fits(image), let space = image.colorSpace, space.model == .rgb,
              let context = CGContext(data: nil, width: image.width, height: image.height, bitsPerComponent: 8,
                                      bytesPerRow: 0, space: space,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { throw Failure.invalid(url.lastPathComponent) }
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        guard let pixels = context.data else { throw Failure.invalid(url.lastPathComponent) }
        defer { withExtendedLifetime(context) {} }
        let stride = context.bytesPerRow
        let width = image.width / sheet.columns, height = image.height / sheet.rows
        var cells = [Int: Range<Int>]()
        for index in indices.sorted() {
            let left = (index % sheet.columns) * width * 4
            let top = (index / sheet.columns) * height
            var rows = Data(capacity: width * height * 4)
            for y in top..<(top + height) {
                let offset = y * stride + left
                rows.append(pixels.advanced(by: offset).assumingMemoryBound(to: UInt8.self), count: width * 4)
            }
            let start = payload.count
            payload.append(try (rows as NSData).compressed(using: .lzfse) as Data)
            cells[index] = start..<payload.count
        }
        return PoseBook(columns: sheet.columns, rows: sheet.rows, width: width, height: height, cells: cells)
    }
}
