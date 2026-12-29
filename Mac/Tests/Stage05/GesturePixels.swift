import AppKit

extension MotionPixels {
    static func compareGestures(_ bundle: Bundle, images: CastArt, target: MotionTarget) {
        let plan = VillageState(seed: 1, streets: [.east, .west]).schedule
        let away = plan.smithAway.lowerBound
        compare("Smith", bundle, target, book: images.smith, count: 208, samples: 420,
                visits: [(SmithPage.forge, 0), (.exchange, plan.take), (.doorway, away), (.visit, away)]) {
            $0.smith($1)
        }
        let nap = Calico.actions(seed: 1, lap: 0).first { $0.clip == "nap" }!
        compare("Calico", bundle, target, book: images.cat, count: 299, samples: 602,
                visits: [(CalicoPage.watch, 0), (.move, 450), (.sleep, nap.start)]) {
            $0.calico($1)
        }
    }

    /// Compare the complete extent of each drawing. The 1× and 2×
    /// placements both fit in the 512-pixel square target.
    private static func compare<Key>(_ label: String, _ bundle: Bundle, _ target: MotionTarget,
                                     book: SpriteBook, count: Int, samples: Int, visits: [(Key, Int)],
                                     pageAt: (MotionLibrary, Key) -> MotionAtlas.Sheet?) {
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
        for (key, tick) in visits {
            state.advance(tick - state.elapsed, streets: [.east, .west])
            autoreleasepool {
                guard let cast = CastArt.prepared(bundle: bundle, state: state, panels: Set(StreetPanel.allCases)),
                      let library = cast.motion, let page = pageAt(library, key) else {
                    fatalError("Missing \(label) drawings")
                }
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
                precondition(missing.large > before, "Invisible \(label) page")
            }
        }
        print(label, "repeated original", control)
        print(label, "hidden control", missing)
        print(label, "full and compact", results, "unique cells", seen.count)
        guard control.changed == 0, seen == Set(0..<count),
              results.samples == samples, results.changed == 0 else { exit(EXIT_FAILURE) }
    }
}
