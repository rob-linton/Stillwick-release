import SwiftUI
import ImageIO

/// Same window sizes and offscreen host as the journal replay. The
/// illustration uses empty timing fields because a save has no live meter.
@MainActor
struct CivicJournalGallery {
    private let bundle: Bundle
    private let folder: URL

    init() throws {
        folder = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        guard let art = Bundle(path: CommandLine.arguments[2]) else {
            throw CocoaError(.fileNoSuchFile)
        }
        bundle = art
        NSApplication.shared.setActivationPolicy(.prohibited)
    }

    func render(_ state: VillageState, focus: Int?, name: String) {
        let book = JournalBook(state, archive: nil)
        let picture = JournalArt.panorama(state.season, bundle: bundle)!
        for (tab, suffix, w, h) in [(JournalTab.places, "", 976, 708), (.places, "Compact", 820, 560),
                                   (.live, "Live", 976, 708), (.society, "Activity", 976, 708)] {
            autoreleasepool {
                let page = JournalView(book: book, panorama: picture, aiEnabled: true, refresh: {},
                                       bundle: bundle, tab: tab, society: .activity, places: .proposals,
                                       proposal: focus)
                let host = NSHostingView(rootView: page)
                host.sizingOptions = []
                let box = NSRect(x: 0, y: 0, width: w, height: h)
                let window = NSWindow(contentRect: box, styleMask: .borderless, backing: .buffered, defer: false)
                window.isReleasedWhenClosed = false
                window.contentView = host
                window.displayIfNeeded()
                RunLoop.main.run(until: Date().addingTimeInterval(0.3))
                host.layoutSubtreeIfNeeded()
                precondition(host.bounds.size == box.size)
                let pixels = host.bitmapImageRepForCachingDisplay(in: host.bounds)!
                host.cacheDisplay(in: host.bounds, to: pixels)
                save(pixels.cgImage!, name + suffix)
                window.close()
            }
        }
        let cards = FeedChange.recent(state)
        if !cards.isEmpty {
            let parent = CALayer()
            parent.bounds = CGRect(x: 0, y: 0, width: 1728, height: 1117)
            let feed = FeedLayer()
            let reading = AIReading(enabled: true, microseconds: nil)
            feed.update(cards, at: state.elapsed, reading: reading, besideScroll: false, on: parent)
            precondition(feed.hasEntry && feed.hasTiming)
            let meter = FeedPerformance.frame(in: parent.bounds, besideScroll: false)!
            let top = FeedLayer.frame(in: parent.bounds, besideScroll: false)!
            let lower = FeedLayer.lowerFrame(below: top, in: parent.bounds)!
            precondition(top.maxY < meter.minY && top.minY > lower.maxY)
            let area = meter.union(cards.count > 1 ? lower : top)
            let canvas = CGContext(data: nil, width: Int(2 * area.width), height: Int(2 * area.height),
                                   bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                   bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            canvas.scaleBy(x: 2, y: 2)
            canvas.translateBy(x: -area.minX, y: -area.minY)
            parent.render(in: canvas)
            save(canvas.makeImage()!, name + "Banners")
            feed.remove()
        }
        print("Rendered", name, "in", folder.path)
    }

    private func save(_ image: CGImage, _ title: String) {
        let file = folder.appendingPathComponent(title + ".png")
        let destination = CGImageDestinationCreateWithURL(file as CFURL, "public.png" as CFString, 1, nil)!
        CGImageDestinationAddImage(destination, image, nil)
        precondition(CGImageDestinationFinalize(destination))
    }
}
