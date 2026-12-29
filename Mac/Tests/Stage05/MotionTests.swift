import AppKit
import QuartzCore

@main @MainActor
enum MotionTests {
    // Invert the actual layer crop to a top-down slot. Never use the remap
    // dictionary under test to decide which drawing a rectangle represents.
    struct Grid: Decodable {
        let columns, rows: Int
        let cells: [Int]
        let margins: MotionLayout.Margins

        func drawing(_ rect: CGRect) -> Int? {
            let x = rect.minX * CGFloat(columns), y = (1 - rect.maxY) * CGFloat(rows)
            let column = Int(x.rounded()), row = Int(y.rounded())
            let index = row * columns + column
            guard abs(x - x.rounded()) < 1e-6, abs(y - y.rounded()) < 1e-6,
                  abs(rect.width * CGFloat(columns) - 1) < 1e-6,
                  abs(rect.height * CGFloat(rows) - 1) < 1e-6,
                  (0..<columns).contains(column), (0..<rows).contains(row),
                  cells.indices.contains(index) else { return nil }
            return cells[index]
        }
    }

    struct Track {
        let name, file: String
        let original: CGImage
        let sheet: Delivery.Sheet
        let pose: (Delivery.Frame) -> Delivery.Pose

        init(_ name: String, _ file: String, _ original: CGImage, _ sheet: Delivery.Sheet,
             _ pose: @escaping (Delivery.Frame) -> Delivery.Pose) {
            self.name = "Stillwick." + name
            self.file = file
            self.original = original
            self.sheet = sheet
            self.pose = pose
        }
    }

    static func check(_ run: WalkingPath.Run, key: MotionKey, root: URL, images: CastArt) throws {
        let art = images.art, route = art.route
        guard let page = MotionAtlas(root: root, key: key, art: art), page.key == key,
              page.covers(run, art: art) else { fatalError("Missing drawings in \(key.folder)") }
        let tracks = [
            Track("FarLeg", "Steps", art.steps, route.legs) { $0.facing < 0 ? $0.near : $0.far },
            Track("NearLeg", "Steps", art.steps, route.legs) { $0.facing < 0 ? $0.far : $0.near },
            Track("Apprentice", "Apprentice", art.atlas, route.body) { $0.torso },
            Track("Hair", "Hair", art.hair, route.hair) { $0.hair },
            Track("Head", "Head", art.head, route.heads) { $0.head }
        ]
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }
        let walker = ResidentLayer(art: art, defaults: nil)
        walker.configure(for: key.panel)
        let count = run.frames.count, index = count / 2
        let height = walker.stage.bounds.height, current = run.frames[index]
        let layers = tracks.map { track in walker.stage.sublayers!.first { $0.name == track.name }! }
        precondition(index > 0 && walker.sprites.count == tracks.count)
        walker.walk(run, index: index, images: images, page: page)
        let mask = walker.mask.animation(forKey: "crossing") as! CAKeyframeAnimation
        func checkTiming(_ animation: CAAnimation) {
            precondition(animation.beginTime > 0 && animation.beginTime == mask.beginTime)
            precondition(animation.timeOffset == Double(index) / 60 && animation.duration == Double(count) / 60)
            precondition(!animation.isRemovedOnCompletion && animation.fillMode == .forwards)
        }
        checkTiming(mask)
        precondition(walker.mask.contents as AnyObject? === images.mask(run.masks[index]))
        let changes = run.masks.indices.filter { $0 == 0 || run.masks[$0] != run.masks[$0 - 1] }
        precondition(mask.calculationMode == .discrete && mask.values?.count == changes.count)
        precondition(mask.keyTimes?.map(\.doubleValue) == (changes + [count]).map { Double($0) / Double(count) })
        for (i, tick) in changes.enumerated() {
            precondition(mask.values![i] as AnyObject === images.mask(run.masks[tick]))
        }
        for (track, layer) in zip(tracks, layers) {
            let label = "\(key.folder) \(track.name)"
            let file = root.appendingPathComponent(key.folder).appendingPathComponent(track.file + ".json")
            let grid = try JSONDecoder().decode(Grid.self, from: Data(contentsOf: file))
            let packed = page[track.original]!.image
            precondition(packed !== track.original && layer.contents as AnyObject? === packed && !layer.isHidden, label)
            let pose = track.pose(current)
            precondition(grid.drawing(layer.contentsRect) == pose.cell, label)
            precondition(layer.position == CGPoint(x: pose.x, y: height - pose.y), label)
            let geometry = MarginTests(track: track, image: packed, grid: grid, file: file)
            geometry.check(layer.bounds, anchor: layer.anchorPoint, size: pose.size)
            let group = layer.animation(forKey: "walk") as! CAAnimationGroup
            checkTiming(group)
            let keys = group.animations!.compactMap { $0 as? CAKeyframeAnimation }
            let sizes = keys.first { $0.keyPath == "bounds" }!
            let bounds = sizes.values as! [NSValue]
            precondition(sizes.duration == group.duration && sizes.keyTimes == nil)
            precondition(sizes.calculationMode == .linear && bounds.count == count + 1)
            precondition(bounds[count].rectValue == bounds[count - 1].rectValue)
            let crop = keys.first { $0.keyPath == "contentsRect" }!
            let move = keys.first { $0.keyPath == "position" }!
            let rects = crop.values as! [NSValue], points = move.values as! [NSValue]
            precondition(crop.duration == group.duration && crop.calculationMode == .discrete && crop.keyTimes == nil)
            precondition(move.duration == group.duration && move.calculationMode == .linear)
            precondition(rects.count == count && points.count == count + 1 && points[count] == points[count - 1])
            for i in run.frames.indices {
                let sample = track.pose(run.frames[i])
                geometry.check(bounds[i].rectValue, anchor: layer.anchorPoint, size: sample.size)
                precondition(grid.drawing(rects[i].rectValue) == sample.cell, "\(label) drawing at \(i)")
                precondition(points[i].pointValue == CGPoint(x: sample.x, y: height - sample.y), "\(label) at \(i)")
            }
        }

        walker.stand(run, index: index, resting: true, images: images, page: page)
        precondition(walker.mask.animation(forKey: "crossing") == nil)
        for (track, layer) in zip(tracks, layers) {
            let pose = track.pose(current)
            precondition(layer.contents as AnyObject? === track.original && !layer.isHidden)
            precondition(layer.animation(forKey: "walk") == nil && layer.contentsRect == track.sheet.rect(pose.rest))
            MarginTests.reset(layer, track: track, size: current.size)
            precondition(images.restingCell(track.original, rect: layer.contentsRect) != nil, track.name)
        }

        // A hidden crossing must drop even the last in-flight packed image.
        walker.walk(run, index: count - 1, images: images, page: page)
        for (track, layer) in zip(tracks, layers) {
            precondition(layer.contents as AnyObject? === page[track.original]!.image)
        }
        walker.stand(nil, index: 0, resting: true, images: images)
        precondition(walker.mask.animation(forKey: "crossing") == nil)
        precondition(layers.allSatisfy { $0.isHidden && $0.contents == nil && $0.animation(forKey: "walk") == nil })
        walker.walk(run, index: index, images: images)
        for (track, layer) in zip(tracks, layers) {
            precondition(!layer.isHidden && layer.contents as AnyObject? === track.original)
            precondition(layer.contentsRect == track.sheet.rect(track.pose(current).cell))
            MarginTests.reset(layer, track: track, size: track.pose(current).size)
        }
        walker.walk(run, index: index, images: images, page: page)
        walker.awaitDrawings(run, index: index, images: images)
        for (track, layer) in zip(tracks, layers) {
            MarginTests.reset(layer, track: track, size: current.size)
            precondition(!layer.isHidden && layer.animation(forKey: "walk") == nil)
            precondition(layer.contentsRect == CGRect(x: 0, y: 0, width: 1, height: 1))
            let cell = layer.contents as! CGImage
            precondition(cell.width == track.original.width / track.sheet.columns)
            precondition(cell.height == track.original.height / track.sheet.rows)
        }
        walker.stand(nil, index: 0, resting: true, images: images)
    }

    /// The other three sheets can be healthy while a single crop is
    /// missing. Fall back for the whole run, including both legs.
    static func incomplete(_ images: CastArt, from root: URL) throws {
        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: tmp) }
        var state = VillageState(seed: 71, streets: [])
        let span = state.schedule.spans.first { $0.action == .thank }!
        state.advance(span.begin, streets: [])
        let run = WalkingPath(activity: span, panel: .market, route: images.art.route, trip: nil).runs[0]
        let key = MotionKey(action: .thank, panel: .market, first: 0)
        try FileManager.default.createDirectory(at: tmp, withIntermediateDirectories: true)
        let copy = tmp.appendingPathComponent(key.folder)
        try FileManager.default.copyItem(at: root.appendingPathComponent(key.folder), to: copy)
        let index = copy.appendingPathComponent("Steps.json")
        // Isolate the coverage check. Every drawing except one must be
        // available and there must be no unrelated prefetch failure.
        let requested = MotionPlan(route: images.art.route).required(state, visible: [.market])
        precondition(requested == [key])
        let data = try Data(contentsOf: index)
        let grid = try JSONDecoder().decode(Grid.self, from: data)
        let cell = run.frames[0].near.cell
        let legs = images.art.route.legs
        let other = (0..<(legs.columns * legs.rows)).first { !grid.cells.contains($0) }!
        precondition(grid.cells.contains(cell))
        var map = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        map["cells"] = grid.cells.map { $0 == cell ? other : $0 }.sorted()
        try JSONSerialization.data(withJSONObject: map).write(to: index, options: .atomic)
        let page = MotionAtlas(root: tmp, key: key, art: images.art)!
        precondition(!page.covers(run, art: images.art))
        let library = MotionLibrary(root: tmp, art: images.art, state: state, panels: [.market])
        precondition(!library.needsOriginals)
        precondition(library.select(key, run: run) == nil && library.needsOriginals)
        print("One absent shoe drawing triggered fallback only at selection")
        let missing = MotionLibrary(root: tmp.appendingPathComponent("absent"), art: images.art,
                                    state: state, panels: [.market])
        precondition(missing.needsOriginals && missing.select(key, run: run) == nil)
    }

    /// Queue the current sheet, suspend before its completion can run,
    /// then verify that it neither draws nor admits the next movement.
    static func interruptedLoad(_ bundle: Bundle) async throws {
        let state = VillageState(seed: 71, streets: .east)
        let images = CastArt.prepared(bundle: bundle, state: state, panels: [.east])!
        let library = images.motion!
        let span = state.schedule.spans[0]
        let run = WalkingPath(activity: span, panel: .market, route: images.art.route, trip: nil).runs[0]
        let key = MotionKey(action: .deliver, panel: .market, first: 0)
        let walker = ResidentLayer(art: images.art, defaults: nil)
        walker.stand(run, index: 0, resting: true, images: images)
        let parts = walker.sprites.map(\.layer)
        parts.last!.contentsRect = .zero
        RestingScene.hold(parts, images: images)
        precondition(parts.allSatisfy { $0.contents == nil })
        precondition(walker.tray.contents != nil)
        walker.awaitDrawings(run, index: 0, images: images)
        precondition(parts.allSatisfy { $0.contents != nil && $0.contentsRect.width == 1 })
        var callbacks = 0
        library.update(state, panels: [.market]) { callbacks += 1 }
        precondition(library.select(key, run: run) == nil && !library.needsOriginals)
        library.suspend()
        for _ in 0..<400 where !library.idle { try await Task.sleep(for: .milliseconds(10)) }
        precondition(library.idle && callbacks == 0)
        library.update(state, panels: [.market]) { callbacks += 1 }
        precondition(library.select(key, run: run) == nil && !library.needsOriginals)
        for _ in 0..<400 where callbacks == 0 { try await Task.sleep(for: .milliseconds(10)) }
        precondition(library.select(key, run: run)?.key == key && !library.needsOriginals)
        library.suspend()
        for _ in 0..<400 where !library.idle { try await Task.sleep(for: .milliseconds(10)) }
        precondition(callbacks == 1 && library.idle)
        print("Cancelled motion load, no late redraw and one fresh admission passed")
    }

    /// A failed lookahead must start recovery before the actor asks
    /// for the drawing. No new job or redraw should follow that failure.
    static func missingPrefetch(_ images: CastArt) async throws {
        let state = VillageState(seed: 71, streets: .east)
        let empty = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let library = MotionLibrary(root: empty, art: images.art, state: state, panels: [.east])
        precondition(library.idle && !library.needsOriginals)
        var callbacks = 0
        library.update(state, panels: [.market]) { callbacks += 1 }
        for _ in 0..<400 where callbacks == 0 { try await Task.sleep(for: .milliseconds(10)) }
        precondition(library.needsOriginals && callbacks == 1)
        library.suspend()
        library.update(state, panels: [.market]) { callbacks += 1 }
        precondition(library.idle && callbacks == 1)
        print("Failed movement prefetch requested one fallback before the actor appeared")
    }

    static func main() async throws {
        let args = CommandLine.arguments
        guard args.count == 3, let bundle = Bundle(path: args[1]), let images = CastArt(bundle: bundle),
              images.motion == nil else { fatalError("Missing app or unexpected automatic motion load") }
        let root = URL(fileURLWithPath: args[2], isDirectory: true)
        MarginTests.invalid()
        MotionPlanTests.check(images)
        try incomplete(images, from: root)
        var seen = Set<Activity>(), folders = Set<String>(), total = 0, swaps = 0
        for (number, wing) in [(0, District.east), (1, District.west)] {
            let job = Errand(number: number, previous: .market, available: wing, seed: 557)
            for s in Schedule(job).spans where seen.insert(s.action).inserted {
                let shorter: [Int] = s.action == .watchWater ? [140] : (s.action == .observe ? [238] : [])
                for length in [s.source.count] + shorter {
                    let span = ActivitySpan(action: s.action, begin: s.begin, length: length, source: s.source)
                    for panel in StreetPanel.allCases {
                        let path = WalkingPath(activity: span, panel: panel, route: images.art.route,
                                               trip: images.journey(for: s.action))
                        for run in path.runs {
                            let key = MotionKey(action: s.action, panel: panel, first: run.first)
                            precondition(folders.insert(key.folder).inserted == (length == s.source.count))
                            precondition(path.run(at: run.first - 1) == nil && path.run(at: run.end) == nil)
                            try autoreleasepool { try check(run, key: key, root: root, images: images) }
                            swaps += run.frames.filter { $0.facing < 0 && $0.far.cell != $0.near.cell }.count
                            total += 1
                        }
                    }
                }
            }
        }
        precondition(folders.count == 19 && total == 21 && swaps > 0)
        MarginTests.totals()
        try await interruptedLoad(bundle)
        try await missingPrefetch(images)
        try SmithPageTests.check(bundle)
        try await GestureSheetTests.calico(images, root: root)
        try await CalicoPageTests.check(bundle)
        try await SmithLoadingTests.visit(bundle)
        guard try await SmithLoadingTests.priority(images, root: root) else {
            fatalError("Scheduled a future movement before a waiting resident")
        }
        print("Checked 19 motion packs and two shortened waits on five tracks, \(swaps) distinct reversed leg pairs")
    }
}
