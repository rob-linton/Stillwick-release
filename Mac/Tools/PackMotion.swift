import CoreGraphics
import Foundation
import ImageIO

/// Build full-resolution pages. Only shared empty borders may be omitted.
@main enum PackMotion {
    enum Failure: Error {
        case invalid(String)
        case differentPixels(URL, cell: Int, row: Int)
    }

    struct Pack {
        let folder: String
        let torso, legs, hair, head: [Int]

        init(folder: String, frames: [Delivery.Frame]) {
            self.folder = folder
            torso = Set(frames.map { $0.torso.cell }).sorted()
            legs = Set(frames.flatMap { [$0.near.cell, $0.far.cell] }).sorted()
            hair = Set(frames.map { $0.hair.cell }).sorted()
            head = Set(frames.map { $0.head.cell }).sorted()
        }
    }

    static func main() throws {
        let args = CommandLine.arguments
        guard args.count == 3 else { throw Failure.invalid("Usage: PackMotion INPUT_DIRECTORY OUTPUT_DIRECTORY") }
        let input = URL(fileURLWithPath: args[1], isDirectory: true)
        let output = URL(fileURLWithPath: args[2], isDirectory: true)
        let data = try Data(contentsOf: input.appendingPathComponent("Delivery.json"))
        let route = try JSONDecoder().decode(Delivery.self, from: data)
        guard route.valid, route.fps == StreetJourney.fps else { throw Failure.invalid("Delivery.json") }
        let packs = try movements(route)
        for pack in packs {
            try FileManager.default.createDirectory(at: output.appendingPathComponent(pack.folder),
                withIntermediateDirectories: true)
        }

        // Keep just one source bitmap alive across all the movements using it.
        let sheets: [(String, Delivery.Sheet, KeyPath<Pack, [Int]>)] = [
            ("Apprentice", route.body, \.torso), ("Steps", route.legs, \.legs),
            ("Hair", route.hair, \.hair), ("Head", route.heads, \.head)
        ]
        for (name, sheet, indices) in sheets {
            try autoreleasepool {
                let source = try decode(input.appendingPathComponent(name + ".png"))
                guard source.width % sheet.columns == 0, source.height % sheet.rows == 0 else {
                    throw Failure.invalid("Uneven cell boundaries in \(name)")
                }
                for pack in packs {
                    let base = output.appendingPathComponent(pack.folder).appendingPathComponent(name)
                    try write(source, sheet: sheet, cells: pack[keyPath: indices], to: base, trim: true)
                }
                print("Verified \(packs.count) movement sheets for \(name)")
            }
        }
        try gestures("Smith", pages: SmithPage.allCases, count: 208, input: input, output: output)
        // The last slot in the cat's 15 × 20 source grid is empty.
        try gestures("Calico", pages: CalicoPage.allCases, count: 299, input: input, output: output)
    }

    private struct GestureIndex: Decodable {
        struct Clip: Decodable { let cells: [Int] }
        let clips: [String: Clip]
    }

    private static func gestures(_ actor: String, pages: [some GesturePage], count: Int,
                                 input: URL, output: URL) throws {
        let data = try Data(contentsOf: input.appendingPathComponent(actor + ".json"))
        let sheet = try JSONDecoder().decode(Delivery.Sheet.self, from: data)
        let index = try JSONDecoder().decode(GestureIndex.self, from: data)
        let source = try decode(input.appendingPathComponent(actor + ".png"))
        guard sheet.valid, source.width % sheet.columns == 0, source.height % sheet.rows == 0,
              Set(index.clips.keys) == Set(pages.flatMap(\.clips)) else { throw Failure.invalid(actor) }
        let directory = output.appendingPathComponent(actor, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        var covered = Set<Int>()
        for page in pages {
            var ids = Set<Int>()
            for name in page.clips {
                guard let clip = index.clips[name], !clip.cells.isEmpty else { throw Failure.invalid(name) }
                ids.formUnion(clip.cells)
            }
            try write(source, sheet: sheet, cells: ids.sorted(), to: directory.appendingPathComponent(page.rawValue))
            covered.formUnion(ids)
        }
        guard covered == Set(0..<count) else { throw Failure.invalid("Missing \(actor) cells") }
        print("Verified", covered.count, actor, "drawings across", pages.count, "sheets")
    }

    static func movements(_ route: Delivery) throws -> [Pack] {
        var sources = [Activity: Range<Int>]()
        var packs = [Pack]()
        var covered = Set<Int>()
        // The first errand crosses the bridge and the second takes the shortcut.
        for wing in [District(), .east, .west] {
            for number in 0...1 {
                let job = Errand(number: number, previous: .market, available: wing, seed: 71)
                for span in Schedule(job).spans {
                    let action = span.action
                    if let previous = sources[action] {
                        guard previous == span.source else { throw Failure.invalid("Inconsistent \(action) range") }
                        continue
                    }
                    sources[action] = span.source
                    let trip: StreetJourney?
                    if action == .east || action == .west {
                        trip = StreetJourney(to: job.visit.panel, route: route)
                    } else {
                        guard span.source.lowerBound >= 0, span.source.upperBound <= route.frames.count else {
                            throw Failure.invalid("Out-of-range \(action)")
                        }
                        covered.formUnion(span.source)
                        trip = nil
                    }
                    // A short random wait may skip poses. Pack the full drawing range.
                    let raw = ActivitySpan(action: action, begin: 0, length: span.source.count, source: span.source)
                    let count = packs.count
                    for panel in StreetPanel.allCases {
                        let path = WalkingPath(activity: raw, panel: panel, route: route, trip: trip)
                        for run in path.runs {
                            let folder = "\(action.rawValue)-\(panel.rawValue)-\(run.first)"
                            packs.append(Pack(folder: folder, frames: run.frames))
                        }
                    }
                    guard packs.count - count == (trip == nil ? 1 : 3) else {
                        throw Failure.invalid("Missing or unexpected runs for \(action)")
                    }
                }
            }
        }
        // Activity does not conform to CaseIterable. Keep this check independent
        // of the scheduled spans so even an absent shortcut fails the build.
        let required: Set<Activity> = [
            .deliver, .waitAtForge, .offer, .thank, .east, .returnToRiver, .watchWater, .climb,
            .observe, .descend, .shortcut, .west, .visitCounter, .collect, .leave
        ]
        guard Set(sources.keys) == required, covered.count == route.frames.count,
              Set(packs.map(\.folder)).count == 19 else {
            throw Failure.invalid("Incomplete movement coverage")
        }
        return packs
    }

    static func bitmap(_ width: Int, _ height: Int, space: CGColorSpace) throws -> CGContext {
        guard let buffer = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
            bytesPerRow: 0, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
            throw Failure.invalid("Cannot allocate \(width) × \(height) bitmap")
        }
        return buffer
    }

    static func decode(_ url: URL, into space: CGColorSpace? = nil) throws -> CGContext {
        try autoreleasepool {
            let options = [kCGImageSourceShouldCache: false] as CFDictionary
            guard let file = CGImageSourceCreateWithURL(url as CFURL, nil),
                  let image = CGImageSourceCreateImageAtIndex(file, 0, options),
                  let color = space ?? image.colorSpace else { throw Failure.invalid(url.path) }
            let buffer = try bitmap(image.width, image.height, space: color)
            buffer.setBlendMode(.copy)
            buffer.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
            return buffer
        }
    }

    static func write(_ source: CGContext, sheet: Delivery.Sheet, cells: [Int], to base: URL, trim: Bool = false) throws {
        guard let space = source.colorSpace, !cells.isEmpty,
              cells.allSatisfy({ (0..<(sheet.columns * sheet.rows)).contains($0) }) else {
            throw Failure.invalid(base.path)
        }
        let originalWidth = source.width / sheet.columns, originalHeight = source.height / sheet.rows
        let edge = trim ? try borders(source, sheet: sheet, cells: cells) : MotionLayout.Margins.zero
        let w = originalWidth - edge.left - edge.right, h = originalHeight - edge.top - edge.bottom
        let columns = Int(ceil(sqrt(Double(cells.count * h) / Double(w))))
        let rows = (cells.count + columns - 1) / columns
        let layout = MotionLayout(columns: columns, rows: rows, cells: cells, margins: trim ? edge : nil)
        guard layout.drawing(sheet, width: originalWidth, height: originalHeight) != nil else {
            throw Failure.invalid(base.path)
        }
        let png = base.appendingPathExtension("png")
        let width = columns * w, height = rows * h
        guard columns <= 96, rows <= 96 else { throw Failure.invalid("Oversized layout \(base.path)") }

        // Both passes use native row strides, including any Core Graphics padding.
        func transfer(_ page: CGContext) throws {
            defer { withExtendedLifetime((source, page)) {} }
            guard page.width == width, page.height == height,
                  let original = source.data, let packed = page.data else { throw Failure.invalid(png.path) }
            let stride = source.bytesPerRow, pageStride = page.bytesPerRow
            let bytes = w * 4
            for (slot, cell) in cells.enumerated() {
                let sourceY = (cell / sheet.columns) * originalHeight + edge.top
                let sourceX = (cell % sheet.columns) * originalWidth + edge.left
                let from = sourceY * stride + sourceX * 4
                let to = (slot / columns) * h * pageStride + (slot % columns) * bytes
                for row in 0..<h {
                    let a = original.advanced(by: from + row * stride)
                    let b = packed.advanced(by: to + row * pageStride)
                    memcpy(b, a, bytes)
                }
            }
        }

        try autoreleasepool {
            let page = try bitmap(width, height, space: space)
            page.clear(CGRect(x: 0, y: 0, width: width, height: height))
            try transfer(page)
            guard let image = page.makeImage(),
                  let writer = CGImageDestinationCreateWithURL(png as CFURL, "public.png" as CFString, 1, nil)
            else { throw Failure.invalid(png.path) }
            CGImageDestinationAddImage(writer, image, nil)
            guard CGImageDestinationFinalize(writer) else { throw Failure.invalid(png.path) }
        }
        try verify(source, sheet: sheet, page: decode(png, into: space), layout: layout, url: png)
        try JSONEncoder().encode(layout).write(to: base.appendingPathExtension("json"))
    }
}
