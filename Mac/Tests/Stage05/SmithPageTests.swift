import AppKit
import QuartzCore

@MainActor
enum SmithPageTests {
    static func check(_ bundle: Bundle) throws {
        var ids = Set<Int>(), keys = 0, predicates = 0
        for (seed, wing) in [(UInt64(1), StreetPanel.west), (2, StreetPanel.east)] {
            let visible = Set(StreetPanel.allCases)
            var state = VillageState(seed: seed, streets: [.east, .west])
            precondition(state.job.smith.panel == wing)
            let plan = state.schedule
            // Before greeting, before pickup, and in the middle of the walk.
            for tick in [0, plan.take - 1, plan.smithAway.lowerBound + 199] {
                state.advance(tick - state.phase, streets: [.east, .west])
                try autoreleasepool {
                    guard let images = CastArt.prepared(bundle: bundle, state: state, panels: visible),
                          let library = images.motion, library.packsSmith else { throw Issue.art }
                    let work = Workshop.action(state)
                    let key = SmithPage.market(work, schedule: plan)
                    guard let page = library.smith(key) else { throw Issue.market }
                    check(page, key: key, in: images, cells: &ids)
                    let forge = GestureLayer("Smith", images.smith, z: 0.5)
                    forge.show(work, at: tick, cycle: state.round, moving: true, page: page)
                    let pose = images.smith.sample(work, at: tick)
                    precondition(forge.sprite.contents as AnyObject? === page.image)
                    precondition(forge.sprite.contentsRect == page.rects[pose.cell])
                    if let frames = forge.sprite.animation(forKey: "gesture") as? CAKeyframeAnimation {
                        let values = frames.values as! [NSValue]
                        let clip = images.smith.clips[work.clip]!
                        for (i, value) in values.enumerated() {
                            precondition(value.rectValue == page.rects[clip.cells[i % clip.cells.count]])
                        }
                    } else { precondition(work.clip == "vacant" || work.clip == "rest") }
                    forge.show(work, at: tick, cycle: state.round, moving: false)
                    precondition(forge.sprite.contents as AnyObject? === images.smith.image)
                    precondition(forge.sprite.contentsRect == images.smith.sheet.rect(pose.cell))
                    RestingScene.hold([forge.sprite], images: images)
                    precondition((forge.sprite.contents as! CGImage).width == images.smith.image.width / images.smith.sheet.columns)

                    if tick > plan.smithAway.lowerBound {
                        guard let visiting = library.smith(.visit) else { throw Issue.street }
                        check(visiting, key: .visit, in: images, cells: &ids)
                        keys += checkTrip(wing, state: state, page: visiting, images: images)
                    }
                }
            }
            predicates += lookahead(seed)
        }
        precondition(ids.count == 208 && keys == 1008)
        print("All", ids.count, "smith cells and", keys, "visit keys matched,", predicates, "lookahead checks")
    }
    private enum Issue: Error { case art, market, street }

    /// Compare bytes using the original cell ID, with an independent
    /// conversion from the normalised lower-left origin to top-down rows.
    private static func check(_ page: MotionAtlas.Sheet, key: SmithPage, in images: CastArt,
                              cells: inout Set<Int>) {
        let smith = images.smith
        let expected = Set(key.clips.flatMap { smith.clips[$0]!.cells })
        precondition(Set(page.rects.keys) == expected)
        let image = page.image
        let destination = CGContext(data: nil, width: image.width, height: image.height,
            bitsPerComponent: 8, bytesPerRow: 0, space: smith.image.colorSpace!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        destination.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        let packed = destination.data!
        let w = smith.image.width / smith.sheet.columns, h = smith.image.height / smith.sheet.rows
        for id in expected {
            let rect = page.rects[id]!
            let x = Int((rect.minX * CGFloat(image.width)).rounded())
            let y = Int(((1 - rect.maxY) * CGFloat(image.height)).rounded())
            precondition(x >= 0 && x + w <= image.width && y >= 0 && y + h <= image.height)
            precondition(abs(rect.width * CGFloat(image.width) - CGFloat(w)) < 1e-6)
            precondition(abs(rect.height * CGFloat(image.height) - CGFloat(h)) < 1e-6)
            let cell = images.restingCell(smith.image, rect: smith.sheet.rect(id))!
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

    private static func checkTrip(_ wing: StreetPanel, state: VillageState, page: MotionAtlas.Sheet,
                                  images: CastArt) -> Int {
        let visit = SmithStage(panel: wing, images: images)
        _ = visit.update(state, moving: true)
        let sprite = visit.stage.sublayers!.first!
        precondition(sprite.contents as AnyObject? === page.image && !visit.stage.isHidden)
        let group = sprite.animation(forKey: "visit") as! CAAnimationGroup
        precondition(group.timeOffset == 199.0 / 60 && group.duration == 21)
        let box = group.animations!.compactMap { $0 as? CAKeyframeAnimation }.first { $0.keyPath == "contentsRect" }!
        let values = box.values as! [NSValue]
        for (i, value) in values.enumerated() {
            let tick = Int((Double(i) * 60 / 24).rounded())
            let pose = SmithWalk.sample(on: wing, tick: tick)!
            let drawing = images.smith.sample(pose.gesture, at: tick)
            precondition(value.rectValue == page.rects[drawing.cell])
        }
        _ = visit.update(state, moving: false)
        precondition(sprite.contents as AnyObject? === images.smith.image && (sprite.animationKeys()?.isEmpty ?? true))
        RestingScene.hold([sprite], images: images)
        precondition(sprite.contents != nil && sprite.contentsRect.width == 1)
        var gone = state
        gone.advance(state.schedule.smithAway.upperBound - state.phase, streets: [.east, .west])
        _ = visit.update(gone, moving: true)
        precondition(visit.stage.isHidden && sprite.contents == nil && visit.stage.mask == nil)
        return values.count
    }

    private static func lookahead(_ seed: UInt64) -> Int {
        var checks = 0
        for layout in [District(), .east, .west, [.east, .west]] {
            var state = VillageState(seed: seed, streets: layout)
            let last = state.schedule.end
            for t in stride(from: 0, to: last, by: 23) {
                state.advance(t - state.phase, streets: layout)
                for visible: Set<StreetPanel> in [[], [.west], [.east], [.market], Set(StreetPanel.allCases)] {
                    let pages = SmithPage.required(state, visible: visible)
                    var expected = Set<SmithPage>()
                    var step = state
                    for i in 0...120 {
                        let schedule = step.schedule
                        if visible.contains(.market) {
                            let gesture = Workshop.action(step)
                            let key = SmithPage.market(gesture, schedule: schedule)
                            precondition(key.clips.contains(gesture.clip))
                            expected.insert(key)
                        }
                        if schedule.smithAway.contains(step.phase), visible.contains(step.job.smith.panel) {
                            expected.insert(.visit)
                        }
                        if i < 120 { step.advance(1, streets: District(Array(visible))) }
                    }
                    precondition(Set(pages) == expected && pages.count == expected.count)
                    checks += 1
                }
            }
        }
        return checks
    }
}
