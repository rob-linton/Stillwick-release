import AppKit

/// Compare the actual layer crops on Metal. The packer checks the source
/// bytes separately, before Core Animation filters or scales a drawing.
@main @MainActor enum MotionPixels {
    struct Difference {
        var samples = 0, visible = 0, changed = 0, large = 0, largest = 0

        mutating func add(_ a: [UInt8], _ b: [UInt8]) {
            samples += 1
            for i in stride(from: 0, to: a.count, by: 4) where a[i+3] != 0 || b[i+3] != 0 {
                visible += 1
                var high = 0
                for c in 0..<4 { high = max(high, abs(Int(a[i+c]) - Int(b[i+c]))) }
                if high > 0 { changed += 1 }
                if high > 8 { large += 1 }
                largest = max(largest, high)
            }
        }
    }

    private static var control = Difference(), results = Difference(), missing = Difference()
    private static let scales: [CGFloat] = [1, 2, CGFloat(2234) / 992]

    static func main() {
        guard PowerPolicy.permitsMotion, let target = MotionTarget(),
              let bundle = Bundle(path: CommandLine.arguments[1]),
              let root = bundle.url(forResource: "MotionPages", withExtension: nil),
              let images = CastArt(bundle: bundle) else {
            print("The drawing comparison needs a powered Mac, Metal and both sets of drawings")
            exit(EXIT_FAILURE)
        }
        var seen = Set<Activity>()
        for (number, wing) in [(0, District.east), (1, District.west)] {
            let job = Errand(number: number, previous: .market, available: wing, seed: 557)
            for span in Schedule(job).spans where seen.insert(span.action).inserted {
                for panel in StreetPanel.allCases {
                    let path = WalkingPath(activity: span, panel: panel, route: images.art.route,
                                           trip: images.journey(for: span.action))
                    for run in path.runs {
                        guard PowerPolicy.permitsMotion else { exit(EXIT_FAILURE) }
                        autoreleasepool {
                            let key = MotionKey(action: span.action, panel: panel, first: run.first)
                            check(run, key: key, images: images, root: root, target: target)
                        }
                    }
                }
            }
        }
        print("Repeated original", control)
        print("Hidden actor", missing)
        print("Original and compact", results)
        guard control.changed == 0, missing.samples == 19 * 3, results.large == 0,
              results.samples == 19 * 3 * scales.count else { exit(EXIT_FAILURE) }
        compareGestures(bundle, images: images, target: target)
    }

    private static func check(_ run: WalkingPath.Run, key: MotionKey, images: CastArt,
                              root: URL, target: MotionTarget) {
        let page = MotionAtlas(root: root, key: key, art: images.art)!
        precondition(page.covers(run, art: images.art))
        let walker = ResidentLayer(art: images.art, defaults: nil)
        walker.configure(for: key.panel)
        let previous = missing.large
        for index in [0, run.frames.count / 2, run.frames.count - 1] {
            for scale in scales {
                autoreleasepool {
                    let frame = run.frames[index]
                    let original = target.capture(walker, frame: frame, scale: scale) {
                        walker.stand(run, index: index, resting: false, images: images)
                    }
                    let again = target.capture(walker, frame: frame, scale: scale) {}
                    control.add(original, again)
                    let compact = target.capture(walker, frame: frame, scale: scale) {
                        walker.stand(run, index: index, resting: false, images: images, page: page)
                    }
                    results.add(original, compact)
                    // The market still shows props if the walker is missing.
                    // Compare with all five sprites hidden on every run.
                    if scale == 1 {
                        let absent = target.capture(walker, frame: frame, scale: scale) {
                            walker.sprites.forEach { $0.layer.isHidden = true }
                        }
                        missing.add(absent, compact)
                    }
                }
            }
        }
        guard missing.large - previous > 300 else {
            print("Missing actor in control", key.folder, missing.large - previous)
            exit(EXIT_FAILURE)
        }
    }
}
