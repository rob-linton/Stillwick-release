import SwiftUI
import ImageIO

/// Render the production view hierarchy in an invisible AppKit window.
/// No NSApplication.run(), login changes or changes to the running owner.
@MainActor
struct CommunityGallery {
    private let bundle: Bundle
    private let folder: URL

    init() throws {
        folder = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        guard let art = Bundle(path: CommandLine.arguments[2]) else { throw CocoaError(.fileNoSuchFile) }
        bundle = art
        NSApplication.shared.setActivationPolicy(.prohibited)
    }

    func render(_ state: VillageState, bookmark: JournalCommunityBookmark, name: String,
                tab: JournalTab = .community) {
        let book = JournalBook(state, archive: nil)
        let picture = JournalArt.panorama(state.season, bundle: bundle)!
        for (suffix, w, h) in [("", 976, 708), ("Compact", 820, 560)] {
            autoreleasepool {
                let page = JournalView(book: book, panorama: picture, aiEnabled: true, refresh: {},
                                       bundle: bundle, tab: tab, society: .activity, community: bookmark)
                let host = NSHostingView(rootView: page)
                host.sizingOptions = []
                let box = NSRect(x: 0, y: 0, width: w, height: h)
                let window = NSWindow(contentRect: box, styleMask: .borderless, backing: .buffered, defer: false)
                window.isReleasedWhenClosed = false
                window.contentView = host
                window.displayIfNeeded()
                RunLoop.main.run(until: Date().addingTimeInterval(0.25))
                host.layoutSubtreeIfNeeded()
                precondition(host.bounds.size == box.size)
                let pixels = host.bitmapImageRepForCachingDisplay(in: host.bounds)!
                host.cacheDisplay(in: host.bounds, to: pixels)
                save(pixels.cgImage!, name + suffix)
                window.close()
            }
        }
        print("Rendered", name, "in", folder.path)
    }

    func banners(_ state: VillageState) {
        let cards = FeedChange.recent(state)
        precondition(cards.count == 2)
        let feed = FeedLayer()
        let parent = CALayer()
        parent.bounds = CGRect(x: 0, y: 0, width: 1728, height: 1117)
        let meter = FeedPerformance.frame(in: parent.bounds, besideScroll: false, activity: true)!
        let top = FeedLayer.frame(in: parent.bounds, besideScroll: false, activity: true)!
        let lower = FeedLayer.lowerFrame(below: top, in: parent.bounds)!
        precondition(top.maxY < meter.minY && top.minY > lower.maxY)
        let area = meter.union(lower)
        for task: CognitionTask in [.resident, .community, .forecast, .evaluation, .memory] {
            var reading = AIReading(enabled: true, microseconds: nil)
            // Synthetic timing fixture, for checking labels and layout only.
            reading.language = LanguageReading(model: "Qwen3 14B", phase: task == .forecast ? "ready" : "thinking")
            reading.cognition = CognitionTelemetry(subject: "Theo · Public work", status: "Comparing options",
                                                    pending: 3, runs: 1, activePercent: 0, ageSeconds: 0, task: task)
            feed.update(cards, at: state.elapsed, reading: reading, besideScroll: false, on: parent)
            precondition(feed.hasEntry && feed.hasTiming)
            let canvas = CGContext(data: nil, width: Int(2 * area.width), height: Int(2 * area.height),
                                   bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                   bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            canvas.scaleBy(x: 2, y: 2)
            canvas.translateBy(x: -area.minX, y: -area.minY)
            parent.render(in: canvas)
            save(canvas.makeImage()!, "Banners-" + task.rawValue)
        }
        feed.remove()
    }

    private func save(_ image: CGImage, _ title: String) {
        let url = folder.appendingPathComponent(title + ".png")
        let destination = CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil)!
        CGImageDestinationAddImage(destination, image, nil)
        precondition(CGImageDestinationFinalize(destination))
    }
}
