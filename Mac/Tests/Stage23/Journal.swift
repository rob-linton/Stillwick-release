import AppKit

/// No installed app, model worker, village file or display session needed.
@main @MainActor
enum JournalChecks {
    static let panels = District(StreetPanel.allCases)
    static func main() throws {
        let (state, inquiry, cards) = try replay()
        let fixture = comparisons(state)
        let reading = sample()
        guard CommandLine.arguments.count > 2 else { return }
        let gallery = try JournalGallery()
        let caseID = inquiry.council.inquiries?.closed.last(where: { $0.finding != nil })?.id
        gallery.render(inquiry, .init(inquiry: caseID), "Inquiries")
        gallery.render(state, .init(page: .residents), "Residents")
        gallery.render(state, .init(page: .lessons), "Archive")
        gallery.panel(fixture, .ballots, "ForecastFixture")
        gallery.panel(fixture, .errors, "ErrorsFixture")
        gallery.panel(fixture, .carts, "CartFixture")
        gallery.render(state, .init(page: .notes), "FieldNotes")
        if let cart = state.council.research?.comparisons.last(where: { $0.changed }) {
            gallery.render(state, .init(page: .forecasts, experiment: .carts, cart: cart.tick), "Cart")
        }
        gallery.live(inquiry, reading: reading)
        gallery.save(CommunityFixtures.column(reading, cards: cards), "MeterFixture")
        if CommandLine.arguments.count == 4 {
            let file = URL(fileURLWithPath: CommandLine.arguments[3])
            let trial = try JSONDecoder().decode(VillageState.self, from: Data(contentsOf: file))
            precondition(trial.valid)
            gallery.render(trial, .init(), "TrialInquiries")
            if let review = trial.council.outlook?.forecasts.last(where: { $0.predictions.count == 4 }) {
                gallery.render(trial, .init(page: .forecasts, ballot: review.tick), "TrialForecast")
            }
        }
    }

    static func replay() throws -> (VillageState, VillageState, [FeedChange]) {
        var village = VillageState(seed: 71, streets: panels)
        village.setPace(.generations)
        var trace = FeedTrace(), appearance = [FeedChange]()
        var history = JournalLiveHistory([])
        var captures = 0, updates = 0
        var highlight: VillageState?
        for _ in 0..<(48 * 40) {
            village.advance(NeighbourShift.midpoint, streets: panels)
            let cards = trace.read(village)
            precondition(trace.read(village) == cards && cards.count <= 2)
            guard let latest = cards.last, latest.tick == village.elapsed,
                  latest.source == .inquiry || latest.source == .research else { continue }
            precondition(FeedChange.recent(village).last == latest)
            let lines = JournalLiveLine.reflections(village)
            let old = history.lines
            history.hold()
            history.receive(village.bulletins)
            history.receive(reflections: lines)
            precondition(history.waiting && history.lines == old)
            history.follow()
            let visible = history.lines
            precondition(visible == JournalLiveHistory(village.bulletins, reflections: lines).lines)
            precondition(Set(visible.map(\.id)).count == visible.count)
            precondition(lines.last?.tick == latest.tick && !latest.caption.isEmpty)
            if latest.source == .inquiry {
                captures += 1
                let event = village.council.inquiries!.events.last!
                precondition(latest == FeedChange.inquiry(event))
                if event.kind == .lesson || highlight == nil { highlight = village }
                if cards.count == 2 && (appearance.isEmpty || cards.first?.source == .research) { appearance = cards }
            } else {
                updates += 1
                precondition(latest == FeedChange.research(village.council.research!.events.last!))
            }
        }
        print("Watched 40 days · inquiry banners", captures, "· research updates", updates)
        precondition(captures > 0 && updates > 0 && appearance.count == 2)
        let state = try JSONDecoder().decode(VillageState.self, from: JSONEncoder().encode(village))
        precondition(state == village && state.valid)
        let book = state.council.research!
        let groups = JournalReviewGroup.groups(book.lessons)
        precondition(!groups.isEmpty && groups.count <= 12)
        precondition(groups.reduce(0) { $0 + $1.count } == book.lessons.filter { !$0.early }.count)
        precondition(groups.reduce(0) { $0 + $1.hits } == book.lessons.filter { !$0.early && $0.success }.count)
        print("Public reviews", book.lessons.count, "· private judgements", book.judgements.count,
              "· cart replays", book.comparisons.count)
        return (state, highlight!, appearance)
    }

    static func sample() -> AIReading {
        // Synthetic peak-count layout test. Never present it as measured throughput.
        CommunityFixtures.checkMeter(33_554_432)
        var reading = CommunityFixtures.sample(33_554_432).reading
        let study = ResearchProgress(phase: "Historian", days: 30, records: 12)
        reading.cognition?.research = study
        precondition(FeedGauge.researchText(study) == "30 days  ·  12 reviews")
        precondition(FeedGauge.researchText(nil) == nil)
        precondition(reading.cognition?.valid == true)
        let packet = UUID().uuidString + ".1." + reading.performanceToken!
        precondition(SceneSignal(.performance, object: packet)?.reading == reading)
        return reading
    }
}
