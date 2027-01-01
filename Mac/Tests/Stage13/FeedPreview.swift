import SwiftUI
import ImageIO

/// Draw the real views in memory, with replayed local events and poster
/// art from the supplied saver bundle. No desktop, owner, or saver host.
extension FeedChecks {
    static func render(_ empty: JournalBook, _ snapshot: JournalBook, society: JournalBook, decisions: JournalBook,
                       changes: [FeedChange],
                       measured: AIPerformance, frames: [MeterFrame]) throws {
        let bundle = Bundle(path: CommandLine.arguments[1])!
        let output = URL(fileURLWithPath: CommandLine.arguments[2], isDirectory: true)
        try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
        NSApplication.shared.setActivationPolicy(.prohibited)

        func save(_ image: CGImage, _ file: String) {
            let url = output.appendingPathComponent(file + ".png")
            let writer = CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil)!
            CGImageDestinationAddImage(writer, image, nil)
            precondition(CGImageDestinationFinalize(writer))
        }

        func journal(_ book: JournalBook, _ title: String, tab: JournalTab = .live, small: Bool = false,
                     resident: Int? = nil, lens: JournalMindLens = .outlook,
                     section: SocietySection = .conversations, language: FeedLanguageProof.Moment? = nil) {
            autoreleasepool {
                let picture = JournalArt.panorama(book.state.season, bundle: bundle)!
                var receiver: JournalReaderUpdate?
                let timing = book.state.bulletins.isEmpty ? AIPerformance() : measured
                let performance = language?.performance ?? timing
                let page = JournalView(book: book, panorama: picture, aiEnabled: true, refresh: {},
                                       connect: {
                                           receiver = $0
                                           receiver?.performance(performance)
                                       },
                                       bundle: bundle, sample: language?.performance, tab: tab,
                                       selection: resident, lens: lens, society: section)
                let host = NSHostingView(rootView: page)
                host.sizingOptions = []
                let rect = NSRect(x: 0, y: 0, width: small ? 820 : 976, height: small ? 560 : 708)
                let window = NSWindow(contentRect: rect, styleMask: .borderless, backing: .buffered, defer: false)
                window.isReleasedWhenClosed = false
                window.contentView = host
                window.displayIfNeeded()
                RunLoop.main.run(until: Date().addingTimeInterval(0.3))
                @MainActor func capture(_ title: String) {
                    host.layoutSubtreeIfNeeded()
                    let pixels = host.bitmapImageRepForCachingDisplay(in: host.bounds)!
                    host.cacheDisplay(in: host.bounds, to: pixels)
                    save(pixels.cgImage!, title)
                }
                capture(title)
                if tab == .places || tab == .mind || tab == .society {
                    precondition(receiver == nil && host.bounds.size == rect.size)
                }
                if tab == .live && book.state.bulletins.isEmpty && language == nil {
                    precondition(receiver != nil, "Live page missing subscription")
                    receiver?.performance(AIPerformance(enabled: false))
                    RunLoop.main.run(until: Date().addingTimeInterval(0.1))
                    capture("Disabled")
                    receiver?.performance(measured)
                    receiver?.entries(snapshot.state.bulletins, snapshot.state.lineage.day)
                    receiver?.reflections(JournalLiveLine.reflections(snapshot.state))
                    RunLoop.main.run(until: Date().addingTimeInterval(0.7))
                    capture("CatchUp")
                }
                receiver = nil
                window.close()
            }
        }

        func saver(_ panel: StreetPanel, _ width: Int, _ height: Int, first: Bool = true, scroll: Bool = true,
                   waiting: Bool = false, night: (cards: [FeedChange], reading: AIReading)? = nil,
                   search: MeterFrame? = nil, language: FeedLanguageProof.Moment? = nil, repeatMeter: Bool = false,
                   arrangements: [FeedChange]? = nil) {
            let entries = arrangements ?? language?.entries ?? night?.cards ?? changes
            let url = bundle.url(forResource: panel.poster, withExtension: "jpg")!
            let source = CGImageSourceCreateWithURL(url as CFURL, nil)!
            let image = CGImageSourceCreateImageAtIndex(source, 0, nil)!
            let canvas = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                   space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                   bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
            let bounds = CGRect(x: 0, y: 0, width: width, height: height)
            let scale = max(bounds.width / CGFloat(image.width), bounds.height / CGFloat(image.height))
            let w = CGFloat(image.width) * scale, h = CGFloat(image.height) * scale
            canvas.interpolationQuality = .high
            canvas.draw(image, in: CGRect(x: bounds.midX - w/2, y: bounds.midY - h/2, width: w, height: h))
            let frame = search ?? frames.last!
            let reading = waiting ? AIReading(enabled: true, microseconds: nil) :
                language?.performance.reading ?? night?.reading ?? frame.reading
            // During this first search the two later decisions have yet to occur.
            let overlays = SaverOverlays(welcome: scroll, journal: search == nil, meterEveryDisplay: repeatMeter)
                .onStreet(first: first)
            let activity = overlays.meter && reading.cognition != nil
            if overlays.meter {
                canvas.draw(FeedPerformance.image(reading, besideScroll: overlays.welcome, trace: language?.trace ?? frame.trace)!,
                            in: FeedPerformance.frame(in: bounds, besideScroll: overlays.welcome, activity: activity)!)
            }
            if overlays.welcome {
                canvas.draw(VillageScroll.image(in: bundle)!, in: VillageScroll.frame(in: bounds))
            }
            if overlays.journal, let entry = entries.last {
                let rect = FeedLayer.frame(in: bounds, besideScroll: overlays.welcome, hasMeter: overlays.meter,
                                           activity: activity)!
                canvas.draw(FeedDrawing.image(entry)!, in: rect)
                if let previous = entries.dropLast().last,
                   let lower = FeedLayer.lowerFrame(below: rect, in: bounds) {
                    canvas.draw(FeedDrawing.image(previous)!, in: lower)
                }
            }
            var suffix = waiting ? "Waiting" : night == nil ? "" : "Overnight"
            if !scroll { suffix = "Detached" }
            if search != nil { suffix = "Searching" }
            if arrangements != nil { suffix = "Commitments" }
            if let language = reading.language { suffix += language.phase == "thinking" ? "Thinking" : "Language" }
            save(canvas.makeImage()!, panel.rawValue + String(width) + suffix)
        }
        journal(empty, "Before", small: true)
        journal(snapshot, "Live")
        journal(snapshot, "Compact", small: true)
        for section in SocietySection.allCases {
            let page = "Society" + section.rawValue.replacingOccurrences(of: " ", with: "")
            let source = section == .decisions ? decisions : society
            journal(source, page, tab: .society, section: section)
            journal(source, page + "Compact", tab: .society, small: true, section: section)
        }
        journal(decisions, "DecisionsLive", small: true)
        journal(decisions, "Learning", tab: .mind, resident: decisions.state.social.learning.history.last?.actor,
                lens: .character)
        saver(.market, 1728, 1117, arrangements: FeedChange.recent(decisions.state))
        saver(.market, 1470, 956, arrangements: FeedChange.recent(society.state))
        saver(.market, 1440, 900, arrangements: FeedChange.recent(society.state))
        saver(.west, 3440, 1440, arrangements: FeedChange.recent(society.state))
        let places = try builtPlaces(empty.state)
        journal(places, "Places", tab: .places)
        journal(places, "PlacesCompact", tab: .places, small: true)
        let minds = places.state.minds
        let studied = minds.residents.filter { $0.reflections > 0 && !$0.memories.isEmpty && !$0.beliefs.isEmpty }
        func detail(_ mind: ResidentMind) -> Int {
            let recent = minds.changes.contains { $0.person == mind.person }
            return (recent ? 20 : 0) + (mind.intention.progress > 0 ? 10 : 0) + mind.beliefs.count
        }
        guard let chosen = studied.max(by: { detail($0) < detail($1) }) else {
            preconditionFailure("Expected a living resident with memories and beliefs")
        }
        journal(places, "Mind", tab: .mind, resident: chosen.person)
        journal(places, "MindCompact", tab: .mind, small: true, resident: chosen.person)
        journal(places, "Beliefs", tab: .mind, resident: chosen.person, lens: .beliefs)
        journal(places, "Memories", tab: .mind, resident: chosen.person, lens: .memories)
        journal(places, "Character", tab: .mind, resident: chosen.person, lens: .character)
        journal(places, "PlansEmpty", tab: .mind, resident: chosen.person, lens: .plans)
        if let proof = try FeedLanguageProof.load() {
            let plans = JournalBook(proof.village, archive: nil)
            if let resident = proof.village.thoughts.last(where: { proof.village.lineage.person($0.actor) != nil }) {
                journal(plans, "Plans", tab: .mind, resident: resident.actor, lens: .plans)
                journal(plans, "PlansCompact", tab: .mind, small: true, resident: resident.actor, lens: .plans)
            }
            if let entry = proof.village.reflections.last(where: { $0.text(in: proof.village.lineage) != nil }) {
                journal(plans, "Reflections", tab: .mind, resident: entry.actor, lens: .reflections)
                journal(plans, "ReflectionsCompact", tab: .mind, small: true, resident: entry.actor, lens: .reflections)
            }
            let complete = proof.moment(proof.sample)
            if !proof.village.social.commitments.isEmpty {
                journal(plans, "DecisionsProof", tab: .society, section: .decisions, language: complete)
                journal(plans, "DecisionsProofCompact", tab: .society, small: true, section: .decisions, language: complete)
            }
            if !PublicExchange.recent(in: proof.village).isEmpty {
                journal(plans, "ConversationProof", tab: .society, language: complete)
                journal(plans, "ConversationProofCompact", tab: .society, small: true, language: complete)
            }
            journal(plans, "ActivityProof", tab: .society, section: .activity, language: complete)
            journal(plans, "ActivityProofCompact", tab: .society, small: true, section: .activity, language: complete)
            saver(.market, 1440, 900, language: complete)
            saver(.west, 3440, 1440, language: complete)
            journal(plans, "Language", language: complete)
            journal(plans, "LanguageCompact", small: true, language: complete)
            saver(.market, 1470, 956, language: complete)
            saver(.market, 1470, 956, scroll: false, language: complete)
            if complete.performance.reading.cognition != nil {
                saver(.market, 1024, 768, language: complete)
            }
            if let sample = proof.active, proof.activeVillage != nil || proof.village.reflections.isEmpty {
                let active = proof.moment(sample)
                let live = proof.activeVillage.map { JournalBook($0, archive: nil) } ?? plans
                journal(live, "Thinking", language: active)
                journal(live, "ThinkingCompact", small: true, language: active)
                saver(.west, 3440, 1440, language: active, repeatMeter: true)
                saver(.market, 1728, 1117, first: false, language: active, repeatMeter: true)
            }
        }
        saver(.market, 1470, 956)
        saver(.market, 1470, 956, scroll: false)
        if let search = frames.last(where: { $0.reading.searching && $0.reading.liveFutures > 0 }) {
            saver(.market, 1470, 956, search: search)
        }
        saver(.market, 1470, 956, waiting: true)
        saver(.market, 1728, 1117)
        saver(.market, 1728, 1117, night: overnight(empty.state))
        saver(.west, 3440, 1440)
        saver(.east, 3440, 1440, first: false)
    }

    private static func builtPlaces(_ opening: VillageState) throws -> JournalBook {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let streets = District(StreetPanel.allCases)
        try VillageLedger(directory: directory).commit(opening, events: [])
        let writer = try VillageStore(support: directory)
        var town = try writer.restore(streets: streets)
        for _ in 0..<40 {
            let receipts = town.advance(48 * NeighbourShift.midpoint, streets: streets)
            writer.save(town, receipts) { preconditionFailure("Places preview could not save") }
            writer.flush()
            let sites = town.places.sites
            if sites.count >= 6, let bench = sites.first, bench.visits >= 2, bench.repairs >= 2,
               town.places.lastVisit?.site == bench.id { break }
        }
        let book = JournalBook(town, archive: writer.archive)
        precondition(book.complete && town.places.sites.first?.built == true)
        return book
    }
}
