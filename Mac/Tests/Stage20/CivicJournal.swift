import AppKit
import CoreText

/// Choose real actions from each resident's own menu. The model name is
/// a caption fixture. No local or remote language service is contacted.
@main @MainActor
enum CivicJournal {
    static let streets = District(StreetPanel.allCases)
    static let half = NeighbourShift.midpoint

    static func main() throws {
        checkRules()
        let result = try replay()
        guard CommandLine.arguments.count >= 3 else { return }
        let gallery = try CivicJournalGallery()
        gallery.render(result.open, focus: result.open.collective.events.last?.id, name: "Proposals")
        gallery.render(result.delay, focus: result.delay.collective.events.last?.id, name: "Delay")
        let outcome = result.finished.collective.events.last { $0.hasModel }
        gallery.render(result.finished, focus: outcome?.id, name: "Outcome")
        if CommandLine.arguments.count == 4 {
            let url = URL(fileURLWithPath: CommandLine.arguments[3])
            let state = try JSONDecoder().decode(VillageState.self, from: Data(contentsOf: url))
            precondition(state.valid && state.reflections.contains { $0.kind == .civic })
            let focus = state.collective.events.last { event in
                event.hasModel && state.collective.projects.contains { $0.id == event.id }
            }
            gallery.render(state, focus: focus?.id, name: "LocalTrial")
        }
    }

    static func checkRules() {
        var town = VillageState(seed: 71, streets: streets), trace = FeedTrace()
        town.useStage20Policy()
        for _ in 0..<(48 * 4) {
            town.advance(half, streets: streets)
            precondition(!trace.read(town).contains { $0.source == .project })
            precondition(!FeedChange.recent(town).contains { $0.source == .project })
        }
        let events = town.collective.events
        precondition(!events.isEmpty && events.allSatisfy { !$0.hasModel })
        let latest = events.last!
        precondition(JournalLiveLine.reflections(town).contains { $0.text == latest.headline && $0.tick == latest.tick })
        print("Rule-driven work in Live, no model credit in the saver")
    }

    static func replay() throws -> (open: VillageState, delay: VillageState, finished: VillageState) {
        var town = VillageState(seed: 71, streets: streets), trace = FeedTrace()
        town.useStage20Policy()
        town.setPace(.generations)
        var open: VillageState?, delay: VillageState?, finished: VillageState?
        var count = 0, best = 0
        for _ in 0..<(48 * 24) {
            town.advance(half - town.elapsed % half, streets: streets)
            let current = trace.read(town)
            // A completed shift can coincide with another civic event.
            if let last = town.collective.events.last(where: { $0.hasModel }),
               last.tick == town.elapsed, last.choice == nil,
               let project = town.collective.projects.first(where: { $0.id == last.id }),
               project.status == .completed {
                precondition(current.last == FeedChange.project(last))
                precondition(FeedChange.recent(town).last == current.last)
                finished = town
            }
            if finished != nil && open != nil && delay != nil && town.collective.events.count == CollectiveLedger.history { break }

            town.advance(10, streets: streets)
            let candidates = CognitionOpportunity.candidates(in: town).filter { $0.kind == .civic }
            guard let next = candidates.first else { continue }
            var order: [CollectiveChoice] = [.agree, .work, .fund, .supply, .propose, .back, .object, .wait]
            if delay == nil { order.insert(.postpone, at: 0) }
            let choice = order.lazy.compactMap { next.options.firstIndex(of: $0.stance.phrase) }.first!
            let offer = next.makeRecord(in: town, choice: choice, aim: .support, model: "Qwen3 14B")!
            var live = JournalLiveHistory(town.bulletins, reflections: JournalLiveLine.reflections(town))
            let before = live.lines
            live.hold()
            var delayed = town, second = trace
            delayed.advance(1, streets: streets)
            _ = second.read(delayed)
            precondition(town.applyReflection(offer) && delayed.applyReflection(offer))
            guard let event = town.collective.events.last else { preconditionFailure("Missing civic record") }
            let cards = trace.read(town)
            precondition(town.valid && event.source == offer.model && event.id == offer.agreement)
            if let tally = event.tally {
                let project = town.collective.projects.first { $0.id == event.id }!
                precondition(tally == "\(project.supporters.count) for, \(project.opponents.count) against")
                precondition(event.headline.contains(tally))
                if event.choice == .object {
                    precondition(project.opponents.contains(event.actor))
                }
            }
            precondition(cards.last == FeedChange.project(event) && cards.count <= 2)
            precondition(second.read(delayed) == cards && trace.read(town) == cards)
            precondition(FeedChange.recent(town).last == cards.last)
            precondition(Set(cards.map(\.tick)).count == cards.count)
            let lines = FeedDrawing.lines(event.headline)
            precondition((1...3).contains(lines.count))
            precondition(lines.allSatisfy { CTLineGetTypographicBounds($0, nil, nil, nil) <= FeedDrawing.lineWidth + 1 })
            let book = JournalBook(town, archive: nil)
            precondition(book.reflectionText(offer) == event.headline)
            live.receive(reflections: JournalLiveLine.reflections(town))
            precondition(live.waiting && live.lines == before)
            live.follow()
            precondition(live.lines.filter { $0.tick == event.tick }.map(\.text) == [event.headline])
            precondition(live.lines.last?.heading.contains(offer.model) == true)
            count += 1
            let active = town.collective.projects.filter { $0.status.active }
            guard let selected = active.first(where: { $0.id == event.id }) else { continue }
            if event.choice == .postpone {
                precondition(selected.request == event.actor && selected.requested == event.tick)
                delay = town
            }
            let score = active.count * 3 + selected.supporters.count + min(2, selected.opponents.count)
            if score > best, active.count > 1, book.complete, event.tally != nil,
               cards.count == 2, cards.allSatisfy({ $0.source == .project }) {
                open = town
                best = score
            }
        }
        guard let open, let delay, let finished else { preconditionFailure("Expected competition, delay and completion") }
        precondition(town.collective.events.count == CollectiveLedger.history)
        let saved = try JSONEncoder().encode(town)
        let restored = try JSONDecoder().decode(VillageState.self, from: saved)
        precondition(FeedChange.recent(restored) == FeedChange.recent(town))
        precondition(JournalLiveLine.reflections(restored) == JournalLiveLine.reflections(town))
        print("Civic receipts", count, "· competition, live hold, delayed projection, completion and history rollover passed")
        return (open, delay, finished)
    }
}
