import AppKit
import CoreText

/// Tests use the public menus but supply scripted answers. No language
/// worker or model is started. Only optional TRIAL.json is a recorded run.
@main @MainActor
enum Community {
    static let streets = District(StreetPanel.allCases)
    static let half = NeighbourShift.midpoint

    static func main() throws {
        let rules = try council()
        let answer = decisions()
        guard CommandLine.arguments.count >= 3 else { return }
        let gallery = try CommunityGallery()
        for (name, mark, state) in [
            ("Council", JournalCommunityBookmark(), rules.motion),
            ("Policies", JournalCommunityBookmark(page: .policies, policy: rules.review.council.reviews.last?.term.policy), rules.review),
            ("Health", JournalCommunityBookmark(page: .health, day: rules.review.council.history.last?.day), rules.review),
            ("Deliberations", JournalCommunityBookmark(page: .minutes, tick: answer.elapsed), answer)
        ] {
            gallery.render(state, bookmark: mark, name: name)
        }
        gallery.render(answer, bookmark: .init(), name: "Live", tab: .live)
        gallery.render(answer, bookmark: .init(), name: "Activity", tab: .society)
        gallery.banners(answer)
        if CommandLine.arguments.count == 4 {
            let url = URL(fileURLWithPath: CommandLine.arguments[3])
            try gallery.trial(at: url)
        }
    }

    static func council() throws -> (motion: VillageState, review: VillageState) {
        var state = VillageState(seed: 71, streets: streets)
        state.useStage21Policy()
        state.setPace(.generations)
        var trace = FeedTrace(), best: VillageState?
        var score = -1, ballots = 0, changed = 0
        for _ in 0..<(48 * 18) {
            let before = state.council.events.last
            state.advance(half, streets: streets)
            let cards = trace.read(state)
            precondition(!cards.contains { $0.source == .councilModel || $0.source == .council })
            guard let event = state.council.events.last, event != before else { continue }
            let lines = JournalLiveLine.reflections(state)
            precondition(lines.contains { $0.text == event.headline && $0.tick == event.tick })
            precondition(Set(lines.map(\.id)).count == lines.count)
            precondition(!LanguageReading.models.contains(event.source))
            ballots += state.council.events.filter { $0.tick == state.elapsed && $0.choice != nil }.count
            changed += state.council.events.filter { $0.tick == state.elapsed && $0.changed }.count
            if let motion = state.council.motion {
                let quality = state.council.seats.count * 4 + motion.supporters.count + motion.opponents.count
                    + (motion.opponents.isEmpty ? 0 : 4) + (motion.policy == nil ? 0 : 3)
                if quality > score { best = state; score = quality }
            }
        }
        guard let best, !state.council.reviews.isEmpty else {
            preconditionFailure("Expected a council and policy review")
        }
        precondition(state.council.history.count == 12 && state.valid)
        let saved = try JSONEncoder().encode(state)
        let restored = try JSONDecoder().decode(VillageState.self, from: saved)
        precondition(JournalLiveLine.reflections(restored) == JournalLiveLine.reflections(state))
        precondition(FeedChange.recent(restored) == FeedChange.recent(state))
        print("Authored decisions", ballots, "changes", changed, "reviews retained", state.council.reviews.count,
              "· history rollover, source, same-tick minutes and reload passed")
        return (best, state)
    }

    static func decisions() -> VillageState {
        var state = VillageState(seed: 71, streets: streets)
        var trace = FeedTrace(), captured: VillageState?
        var count = 0
        for _ in 0..<(48 * 4) {
            state.advance(half - state.elapsed % half + 10, streets: streets)
            _ = trace.read(state)
            guard let next = CognitionOpportunity.candidates(in: state).first(where: { $0.kind == .council }),
                  let record = next.makeRecord(in: state, choice: 0, aim: .support, model: "Qwen3 14B")
            else { continue }
            var screen = state, delayed = trace
            var history = JournalLiveHistory(state.bulletins, reflections: JournalLiveLine.reflections(state))
            let prior = history.lines
            history.hold()
            screen.advance(90, streets: streets)
            _ = delayed.read(screen)
            precondition(state.applyReflection(record) && screen.applyReflection(record))
            let book = JournalBook(state, archive: nil)
            let event = book.councilDecision(record)!
            precondition(event.choice != nil && event.source == record.model && event.tick == record.tick)
            precondition(event.headline == book.reflectionText(record))
            if let tally = event.tally, let motion = state.council.motion {
                precondition(event.headline.hasSuffix(tally))
                precondition(tally == "\(motion.supporters.count) for, \(motion.opponents.count) against")
            }
            let cards = trace.read(state)
            precondition(cards == delayed.read(screen) && cards.last == FeedChange.council(event))
            precondition(cards == trace.read(state) && FeedChange.recent(state).last == cards.last)
            precondition(cards.last?.source == .councilModel && cards.count <= 2)
            let copy = FeedDrawing.lines(event.headline)
            precondition((1...3).contains(copy.count))
            precondition(copy.allSatisfy { CTLineGetTypographicBounds($0, nil, nil, nil) <= FeedDrawing.lineWidth + 1 })
            history.receive(reflections: JournalLiveLine.reflections(state))
            precondition(history.waiting && history.lines == prior)
            history.follow()
            let live = history.lines.filter { $0.tick == record.tick }
            precondition(live.count == 1 && live.first?.heading.contains(record.model) == true)
            count += 1
            if cards.count == 2 && cards.allSatisfy({ $0.source == .councilModel }) {
                if captured == nil || event.policy != nil { captured = state }
            }
        }
        print("Scripted model captions", count, "· held page, attribution, delayed screen and banners passed")
        return captured!
    }
}
