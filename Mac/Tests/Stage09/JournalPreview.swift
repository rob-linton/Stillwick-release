import SwiftUI
import ImageIO

extension JournalTests {
    /// Provide a built app and destination to inspect the journal pages.
    /// Use an unordered window in an accessory process, with no menu.
    static func preview(book: JournalBook, prefix: String = "") throws {
        let args = CommandLine.arguments
        let path = URL(fileURLWithPath: args[1])
        let output = URL(fileURLWithPath: args[2], isDirectory: true)
        try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
        let bundle = Bundle(url: path)!
        let panorama = JournalArt.panorama(book.state.season, bundle: bundle)!
        precondition(JournalArt.portrait(book.people[7]!, day: book.state.lineage.day, bundle: bundle) != nil)
        let application = NSApplication.shared
        application.setActivationPolicy(.prohibited)
        for tab in JournalTab.allCases {
            if !prefix.isEmpty && tab != .trade && tab != .research { continue }
            autoreleasepool {
                let page = JournalView(book: book, panorama: panorama, aiEnabled: true, refresh: {},
                                       bundle: bundle, tab: tab)
                let rect = NSRect(x: 0, y: 0, width: 976, height: 708)
                let host = NSHostingView(rootView: page)
                host.sizingOptions = []
                let window = NSWindow(contentRect: rect, styleMask: .borderless, backing: .buffered, defer: false)
                window.isReleasedWhenClosed = false
                window.contentView = host
                window.displayIfNeeded()
                RunLoop.current.run(until: Date().addingTimeInterval(0.25))
                host.layoutSubtreeIfNeeded()
                let pixels = host.bitmapImageRepForCachingDisplay(in: host.bounds)!
                host.cacheDisplay(in: host.bounds, to: pixels)
                let url = output.appendingPathComponent(prefix + tab.rawValue.replacingOccurrences(of: " ", with: "")+".png")
                let image = CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil)!
                CGImageDestinationAddImage(image, pixels.cgImage!, nil)
                precondition(CGImageDestinationFinalize(image))
                window.close()
            }
        }
    }
}
