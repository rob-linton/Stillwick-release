import AppKit

@MainActor
enum GestureSheetTests {
    /// Compare bytes using the original cell ID, with an independent
    /// conversion from the normalised lower-left origin to top-down rows.
    static func check(_ page: MotionAtlas.Sheet, clips: [String], book: SpriteBook,
                      in images: CastArt, cells: inout Set<Int>) {
        let expected = Set(clips.flatMap { book.clips[$0]!.cells })
        precondition(Set(page.rects.keys) == expected)
        let image = page.image
        let destination = CGContext(data: nil, width: image.width, height: image.height,
            bitsPerComponent: 8, bytesPerRow: 0, space: book.image.colorSpace!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        destination.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        let packed = destination.data!
        let w = book.image.width / book.sheet.columns, h = book.image.height / book.sheet.rows
        for id in expected {
            let rect = page.rects[id]!
            let x = Int((rect.minX * CGFloat(image.width)).rounded())
            let y = Int(((1 - rect.maxY) * CGFloat(image.height)).rounded())
            precondition(x >= 0 && x + w <= image.width && y >= 0 && y + h <= image.height)
            precondition(abs(rect.width * CGFloat(image.width) - CGFloat(w)) < 1e-6)
            precondition(abs(rect.height * CGFloat(image.height) - CGFloat(h)) < 1e-6)
            let cell = images.restingCell(book.image, rect: book.sheet.rect(id))!
            let bytes = cell.dataProvider!.data!
            let original = CFDataGetBytePtr(bytes)!
            for row in 0..<h {
                let start = (y + row) * destination.bytesPerRow + x * 4
                precondition(memcmp(packed + start, original + row * cell.bytesPerRow, w * 4) == 0)
            }
            withExtendedLifetime(bytes) {}
            cells.insert(id)
        }
        withExtendedLifetime(destination) {}
    }

    static func calico(_ images: CastArt, root: URL) async throws {
        var seen = Set<Int>()
        let directory = root.appendingPathComponent("Calico")
        let pages = GesturePages<CalicoPage>(book: images.cat, root: directory)
        for key in CalicoPage.allCases {
            autoreleasepool {
                let page = pages.load(key)!
                check(page, clips: key.clips, book: images.cat, in: images, cells: &seen)
            }
        }
        precondition(seen == Set(0..<299))

        // A valid grid with an unused ID must fail clip validation even
        // when the PNG itself still has the expected dimensions.
        let file = directory.appendingPathComponent("move.json")
        let map = try JSONDecoder().decode(MotionLayout.self, from: Data(contentsOf: file))
        let altered = MotionLayout(columns: map.columns, rows: map.rows,
            cells: Array(map.cells.dropLast()) + [299], margins: nil)
        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: tmp, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tmp) }
        try JSONEncoder().encode(altered).write(to: tmp.appendingPathComponent("move.json"))
        for name in ["watch.json", "watch.png", "move.png"] {
            try FileManager.default.createSymbolicLink(at: tmp.appendingPathComponent(name),
                                                      withDestinationURL: directory.appendingPathComponent(name))
        }
        let cat = images.cat
        precondition(MotionAtlas.read(tmp, name: "move", original: cat.image, grid: cat.sheet) != nil)
        let damaged = GesturePages<CalicoPage>(book: cat, root: tmp)
        precondition(damaged.load(.move) == nil)
        try await prefetch(images, root: root, pages: pages, damaged: false)
        try await prefetch(images, root: root, pages: damaged, damaged: true)
        print("All 299 Calico drawings matched, cancelled fetch discarded and missing turn drawing rejected")
    }

    /// The next startle enters the lookahead at tick 330. Keep every other
    /// request unchanged to isolate cancellation and recovery of the cat.
    private static func prefetch(_ images: CastArt, root: URL, pages: GesturePages<CalicoPage>,
                                 damaged: Bool) async throws {
        var state = VillageState(seed: 71, streets: .east)
        let visible: Set<StreetPanel> = [.market]
        let plan = MotionPlan(route: images.art.route)
        state.advance(329, streets: .east)
        let initial = plan.required(state, visible: visible)
        precondition(CalicoPage.required(state, visible: visible) == [.watch])
        func watching() -> MotionLibrary {
            let library = MotionLibrary(root: root, art: images.art, state: state, panels: visible, calico: pages)
            precondition(!library.needsOriginals && library.calico(.watch) != nil)
            return library
        }
        let library = watching()
        var callbacks = 0
        if !damaged {
            let stopped = watching()
            var next = state
            next.advance(1, streets: .east)
            stopped.update(next, panels: visible) { callbacks += 1 }
            precondition(stopped.calico(.move) == nil && !stopped.needsOriginals)
            stopped.suspend()
            for _ in 0..<400 where !stopped.idle { try await Task.sleep(for: .milliseconds(10)) }
            precondition(stopped.idle && !stopped.needsOriginals && callbacks == 0)
        }
        state.advance(1, streets: .east)
        precondition(plan.required(state, visible: visible) == initial)
        precondition(CalicoPage.required(state, visible: visible) == [.watch, .move])
        library.update(state, panels: visible) { callbacks += 1 }
        precondition(library.calico(.move) == nil && !library.needsOriginals)
        for _ in 0..<400 where callbacks == 0 { try await Task.sleep(for: .milliseconds(10)) }
        precondition(callbacks == 1 && library.needsOriginals == damaged)
        precondition((library.calico(.move) == nil) == damaged)
        library.suspend()
        precondition(library.idle)
    }
}
