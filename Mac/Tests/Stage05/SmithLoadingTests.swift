import AppKit

@MainActor
enum SmithLoadingTests {
    /// A new market joins just before the apprentice changes actions.
    /// Only the current sheets are available. Stop at the first complete
    /// frame, before a missing *future* sheet can start recovery.
    static func priority(_ images: CastArt, root: URL) async throws -> Bool {
        let temporary = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: temporary, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: temporary) }
        let key = MotionKey(action: .deliver, panel: .market, first: 0)
        try FileManager.default.createSymbolicLink(at: temporary.appendingPathComponent(key.folder),
                                                  withDestinationURL: root.appendingPathComponent(key.folder))
        var state = VillageState(seed: 71, streets: .east)
        state.advance(state.schedule.spans[0].end - 1, streets: .east)
        let span = state.schedule.activity(at: state.phase)
        let run = WalkingPath(activity: span, panel: .market, route: images.art.route, trip: nil).runs[0]
        let smith = GesturePages<SmithPage>(book: images.smith, root: root.appendingPathComponent("Smith"))
        let library = MotionLibrary(root: temporary, art: images.art, state: state, panels: [.east], smith: smith)
        var complete = false
        library.update(state, panels: [.market]) {
            if library.needsOriginals { library.suspend(); return }
            if library.smith(.exchange) != nil && library.select(key, run: run) != nil {
                complete = true
                library.suspend()
            }
        }
        precondition(library.select(key, run: run) == nil && library.smith(.exchange) == nil)
        for _ in 0..<400 where !library.idle { try await Task.sleep(for: .milliseconds(10)) }
        return complete && library.idle && !library.needsOriginals
    }

    /// Withdraw a wing before the first page arrives, then restore it
    /// partway through the same walk. A static cell must never latch the
    /// whole round or restart the step sequence at frame zero.
    static func visit(_ bundle: Bundle) async throws {
        var state = VillageState(seed: 1, streets: [.east, .west])
        state.advance(state.schedule.smithAway.lowerBound + 199, streets: [.east, .west])
        let wing = state.job.smith.panel
        let images = CastArt.prepared(bundle: bundle, state: state, panels: [])!
        let library = images.motion!
        let visit = SmithStage(panel: wing, images: images)
        let drawing = visit.stage.sublayers!.first!
        var callbacks = 0
        func join() {
            library.update(state, panels: [wing]) { callbacks += 1 }
            _ = visit.update(state, moving: true)
            precondition(!visit.stage.isHidden && drawing.animation(forKey: "visit") == nil)
            precondition(drawing.contentsRect == CGRect(x: 0, y: 0, width: 1, height: 1))
            let cell = drawing.contents as! CGImage
            precondition(cell.width == images.smith.image.width / images.smith.sheet.columns)
        }
        join()
        library.suspend()
        for _ in 0..<400 where !library.idle { try await Task.sleep(for: .milliseconds(10)) }
        precondition(library.idle && callbacks == 0 && !library.needsOriginals)
        join()
        for _ in 0..<400 where callbacks == 0 { try await Task.sleep(for: .milliseconds(10)) }
        state.advance(17, streets: [.east, .west])
        _ = visit.update(state, moving: true)
        let motion = drawing.animation(forKey: "visit") as! CAAnimationGroup
        precondition(callbacks == 1 && motion.timeOffset == 216.0 / 60)
        precondition(drawing.contents as AnyObject? === library.smith(.visit)?.image)
        library.suspend()
        // The shared loader may already have begun the next resident.
        for _ in 0..<400 where !library.idle { try await Task.sleep(for: .milliseconds(10)) }
        precondition(library.idle && callbacks == 1 && !library.needsOriginals)
        print("Single-cell hold, cancellation and mid-stride smith rejoin passed")
    }
}
