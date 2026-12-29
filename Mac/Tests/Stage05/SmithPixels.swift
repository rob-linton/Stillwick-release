import AppKit

extension MotionPixels {
    /// Compare the complete extent of each drawing. The 1× and 2×
    /// placements both fit in the 512-pixel square target.
    static func compareSmith(_ bundle: Bundle, images: CastArt, target: MotionTarget) {
        let book = images.smith
        let frame = book.sheet.bounds(size: 160)
        let center = CGPoint(x: frame.midX, y: frame.midY)
        precondition(max(frame.width, frame.height) * 2 <= 512)
        let root = CALayer()
        root.bounds = frame
        let actor = CALayer()
        root.addSublayer(actor)
        actor.frame = frame
        var results = Difference(), control = Difference(), missing = Difference()
        var seen = Set<Int>()
        var state = VillageState(seed: 1, streets: [.east, .west])
        let plan = state.schedule
        for (key, tick) in [(SmithPage.forge, 0), (.exchange, plan.take),
                            (.doorway, plan.smithAway.lowerBound), (.visit, plan.smithAway.lowerBound)] {
            state.advance(tick - state.phase, streets: [.east, .west])
            autoreleasepool {
                guard let cast = CastArt.prepared(bundle: bundle, state: state, panels: Set(StreetPanel.allCases)),
                      let page = cast.motion?.smith(key) else { fatalError("Missing smith drawings") }
                let before = missing.large
                for id in page.rects.keys.sorted() {
                    guard PowerPolicy.permitsMotion else { exit(EXIT_FAILURE) }
                    seen.insert(id)
                    for scale: CGFloat in [1, 2] {
                        autoreleasepool {
                            let original = target.capture(root, center: center, scale: scale) {
                                actor.isHidden = false
                                actor.contents = book.image
                                actor.contentsRect = book.sheet.rect(id)
                            }
                            let again = target.capture(root, center: center, scale: scale) {}
                            control.add(original, again)
                            let packed = target.capture(root, center: center, scale: scale) {
                                actor.contents = page.image
                                actor.contentsRect = page.rects[id]!
                            }
                            results.add(original, packed)
                            if scale == 1 && missing.large == before {
                                let absent = target.capture(root, center: center, scale: scale) { actor.isHidden = true }
                                missing.add(absent, packed)
                            }
                        }
                    }
                }
                precondition(missing.large > before, "Invisible smith page")
            }
        }
        print("Smith repeated original", control)
        print("Smith hidden control", missing)
        print("Smith full and compact", results, "unique cells", seen.count)
        guard control.changed == 0 && seen.count == 208 && results.large == 0 else { exit(EXIT_FAILURE) }
    }
}
