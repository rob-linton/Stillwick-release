import SwiftUI
import ImageIO

extension MorningJournalTests {
    /// Use the installed-size views on an unordered window. Render only
    /// replay data and local bundle art supplied on the command line.
    static func render(_ book: JournalBook, _ empty: JournalBook, _ flight: JournalBook, _ latest: JournalBook) throws {
        let args = CommandLine.arguments
        let output = URL(fileURLWithPath: args[2], isDirectory: true)
        try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
        let bundle = Bundle(path: args[1])!
        NSApplication.shared.setActivationPolicy(.prohibited)
        let post = book.state.post
        let cargo = post.letters.last(where: { $0.cargo && $0.phase == .read })!
        let ranked = post.goals.first(where: { $0.learned && $0.id == cargo.goal }) ??
            post.goals.first(where: { $0.learned })!
        let chosen = JournalBookmark(goal: cargo.goal, letter: cargo.id)

        func render(_ title: String, _ tab: JournalTab, focus: JournalBookmark = JournalBookmark(),
                    small: Bool = false, source: JournalBook = book, person: Int? = nil) {
            autoreleasepool {
                let panorama = JournalArt.panorama(source.state.season, bundle: bundle)!
                let page = JournalView(book: source, panorama: panorama, aiEnabled: true, refresh: {},
                                       bundle: bundle, tab: tab, selection: person, bookmark: focus)
                let rect = NSRect(x: 0, y: 0, width: small ? 820 : 976, height: small ? 560 : 708)
                let host = NSHostingView(rootView: page)
                host.sizingOptions = []
                let window = NSWindow(contentRect: rect, styleMask: .borderless, backing: .buffered, defer: false)
                window.isReleasedWhenClosed = false
                window.contentView = host
                window.displayIfNeeded()
                RunLoop.main.run(until: Date().addingTimeInterval(0.3))
                host.layoutSubtreeIfNeeded()
                let pixels = host.bitmapImageRepForCachingDisplay(in: host.bounds)!
                host.cacheDisplay(in: host.bounds, to: pixels)
                let file = output.appendingPathComponent(title + ".png")
                let writer = CGImageDestinationCreateWithURL(file as CFURL, "public.png" as CFString, 1, nil)!
                CGImageDestinationAddImage(writer, pixels.cgImage!, nil)
                precondition(CGImageDestinationFinalize(writer))
                window.close()
            }
        }
        render("PostOffice", .post, focus: chosen)
        render("Ambitions", .ambitions, focus: JournalBookmark(goal: ranked.id))
        render("Stories", .stories, focus: chosen)
        render("Families", .families, person: ranked.owner)
        render("FieldNotes", .research)
        render("Small", .post, focus: chosen, small: true)
        render("FirstDay", .stories, small: true, source: empty)
        render("Airborne", .post, focus: JournalBookmark(letter: flight.state.post.flight!.letter), source: flight)
        render("Expired", .stories, focus: chosen, small: true, source: latest)
    }
}
