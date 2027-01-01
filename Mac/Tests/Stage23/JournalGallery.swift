import SwiftUI
import ImageIO

/// Render the production view hierarchy in an invisible AppKit window.
/// No NSApplication.run(), login changes or changes to the running owner.
@MainActor
struct JournalGallery {
    private let bundle: Bundle
    private let folder: URL

    init() throws {
        folder = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        guard let art = Bundle(path: CommandLine.arguments[2]) else { throw CocoaError(.fileNoSuchFile) }
        bundle = art
        NSApplication.shared.setActivationPolicy(.prohibited)
    }

    func render(_ state: VillageState, _ study: JournalStudyBookmark, _ name: String) {
        let book = JournalBook(state, archive: nil)
        let picture = JournalArt.panorama(state.season, bundle: bundle)!
        let page = JournalView(book: book, panorama: picture, aiEnabled: true, refresh: {},
                               bundle: bundle, tab: .research, study: study)
        capture(page, name)
    }

    func live(_ state: VillageState, reading: AIReading) {
        let book = JournalBook(state, archive: nil)
        let picture = JournalArt.panorama(state.season, bundle: bundle)!
        let sample = CommunityFixtures.sample(nil).snapshot(busyMicroseconds: reading.busyMicroseconds,
                                                            gpu: reading.gpu, language: reading.language,
                                                            cognition: reading.cognition)
        let page = JournalView(book: book, panorama: picture, aiEnabled: true, refresh: {},
                               connect: { $0?.performance(sample) }, bundle: bundle, tab: .live)
        capture(page, "LiveFixture")
    }

    func panel(_ council: VillageCouncil, _ kind: StudyExperiment, _ name: String) {
        let tab = JournalStudyBookmark(page: .forecasts, experiment: kind)
        let page = JournalAlternatives(council: council, selection: .constant(tab), showPolicy: { _ in })
            .foregroundStyle(JournalInk.indigo).background(JournalInk.paper)
            .environment(\.colorScheme, .light)
        capture(page, name)
    }

    private func capture<Page: View>(_ page: Page, _ name: String) {
        for (suffix, w, h) in [("", 976, 708), ("Compact", 820, 560)] {
            autoreleasepool {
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

    func save(_ image: CGImage, _ title: String) {
        let url = folder.appendingPathComponent(title + ".png")
        let destination = CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil)!
        CGImageDestinationAddImage(destination, image, nil)
        precondition(CGImageDestinationFinalize(destination))
    }
}
