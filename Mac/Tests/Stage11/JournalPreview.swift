import SwiftUI
import ImageIO

extension StoryJournalTests {
    /// Pass the path to a built companion and an output folder. Render the
    /// actual pinned journal offscreen without launching a second companion.
    static func render(_ book: JournalBook) throws {
        let app = URL(fileURLWithPath: CommandLine.arguments[1])
        let folder = URL(fileURLWithPath: CommandLine.arguments[2], isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let bundle = Bundle(url: app)!
        let panorama = JournalArt.panorama(book.state.season, bundle: bundle)!
        NSApplication.shared.setActivationPolicy(.prohibited)

        func capture(_ title: String, _ tab: JournalTab, chapter: JournalChapter = .home,
                     filter: JournalFilter = .all, person: Int? = nil, small: Bool = false) {
            autoreleasepool {
                let page = JournalView(book: book, panorama: panorama, aiEnabled: true, refresh: {},
                    bundle: bundle, tab: tab, selection: person, filter: filter, chapter: chapter)
                let host = NSHostingView(rootView: page)
                host.sizingOptions = []
                let rect = NSRect(x: 0, y: 0, width: small ? 820 : 976, height: small ? 560 : 708)
                let window = NSWindow(contentRect: rect, styleMask: .borderless, backing: .buffered, defer: false)
                window.isReleasedWhenClosed = false
                window.contentView = host
                window.displayIfNeeded()
                RunLoop.current.run(until: Date().addingTimeInterval(0.25))
                host.layoutSubtreeIfNeeded()
                let pixels = host.bitmapImageRepForCachingDisplay(in: host.bounds)!
                host.cacheDisplay(in: host.bounds, to: pixels)
                let file = folder.appendingPathComponent(title + ".png")
                let image = CGImageDestinationCreateWithURL(file as CFURL, "public.png" as CFString, 1, nil)!
                CGImageDestinationAddImage(image, pixels.cgImage!, nil)
                precondition(CGImageDestinationFinalize(image))
                window.close()
            }
        }
        capture("Chronicle", .chronicle)
        capture("Favours", .chronicle, filter: .help)
        capture("Gatherings", .chronicle, filter: .gatherings, small: true)
        capture("Household", .families, person: 2)
        capture("Company", .families, chapter: .company, person: 2)
        capture("Career", .families, chapter: .life, person: 7)
        capture("Research", .research)
    }
}
