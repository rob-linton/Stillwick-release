import AppKit
import CoreText

/// Real resident rules in a disposable village. No language model is
/// required. A fourth argument can supply a separately recorded trial.
@main @MainActor
enum Community {
    static let streets = District(StreetPanel.allCases)

    struct Gallery {
        var views: VillageState?
        var offer: VillageState?
        var terms: VillageState?
        var question: VillageState?
    }

    static func main() throws {
        let scenes = try replay()
        let forecast = CommunityFixtures.checks()
        guard CommandLine.arguments.count >= 3 else { return }
        let gallery = try CommunityGallery()
        let village = scenes.views!
        let output = URL(fileURLWithPath: CommandLine.arguments[1])
        gallery.render(village, bookmark: .init(page: .views), name: "CivicViews")
        gallery.render(village, bookmark: .init(), name: "CommunityLive", tab: .live)
        if let lesson = village.council.outlook?.archive.last {
            gallery.render(village, bookmark: .init(page: .policies, policy: lesson.policy, archive: true),
                           name: "VillageMemory")
        }
        if let state = scenes.offer {
            gallery.render(state, bookmark: .init(), name: "OfferingTerms")
        }
        if let state = scenes.terms, let motion = state.council.motion {
            gallery.render(state, bookmark: .init(page: .policies, policy: motion.policy), name: "FreshBallot")
        }
        if let state = scenes.question, let question = state.council.events.last(where: { $0.kind == .answer }) {
            gallery.render(state, bookmark: .init(page: .minutes, tick: question.tick, motion: question.id), name: "Answer")
        }
        CommunityFixtures.render(forecast, in: output, cards: FeedChange.recent(village))
        if CommandLine.arguments.count == 4 {
            let source = URL(fileURLWithPath: CommandLine.arguments[3])
            try gallery.trial(at: source)
            let trial = try JSONDecoder().decode(VillageState.self, from: Data(contentsOf: source))
            if let record = trial.reflections.last(where: { $0.policyEvidence?.rows.first?.horizons != nil }),
               let study = record.policyEvidence {
                CommunityFixtures.forecasts(study, in: output, prefix: "LocalForecast")
                gallery.render(trial, bookmark: .init(page: .views, resident: record.actor), name: "LocalSpeaker")
                print("Recorded", record.model, "· paths", study.rows.count, "· stress cases", study.comparisons)
                try follow(trial, in: gallery)
            }
        }
    }

    /// The copied village uses authored decisions after the recorded
    /// ballot. Show an observation only if the proposal was enacted.
    static func follow(_ trial: VillageState, in gallery: CommunityGallery) throws {
        guard let tick = trial.council.motion?.projection?.tick ?? trial.council.term?.projection?.tick ??
                trial.council.outlook?.forecasts.last?.tick else { return }
        let streets = trial.neighbourhood.district
        var town = trial
        for _ in 0..<(48 * 15) {
            town.advance(NeighbourShift.midpoint, streets: streets)
            guard let observation = town.council.outlook?.forecasts.first(where: { $0.tick == tick }) else {
                if town.council.motion?.projection?.tick != tick && town.council.term?.projection?.tick != tick {
                    print("No enacted policy carrying this forecast")
                    return
                }
                continue
            }
            guard observation.readings.count == 3, let report = observation.report else { continue }
            let restored = try JSONDecoder().decode(VillageState.self, from: JSONEncoder().encode(town))
            precondition(restored.valid && restored == town)
            print("Authored follow-up", report)
            gallery.render(restored, bookmark: .init(page: .policies, policy: observation.policy, archive: true),
                           name: "LocalFollowup")
            return
        }
        preconditionFailure("Adopted rule missing a fourteen-day comparison")
    }

    static func replay() throws -> Gallery {
        var town = VillageState(seed: 71, streets: streets)
        town.useStage22Policy()
        town.setPace(.generations)
        var trace = FeedTrace(), gallery = Gallery()
        var sources = Set<BeliefSource>()
        var score = 0, decisions = 0, visible = 0
        var journal = JournalLiveHistory(town.bulletins)
        for _ in 0..<(48 * 20) {
            let previous = town.council.outlook?.changes.last?.tick
            town.advance(NeighbourShift.midpoint, streets: streets)
            let cards = trace.read(town)
            precondition(cards.count <= 2 && cards == trace.read(town))
            precondition(!cards.contains { $0.source == .councilModel })
            if let motion = town.council.motion {
                if motion.amendment?.pending == true { gallery.offer = town }
                if motion.condition != nil { gallery.terms = town }
            }
            let events = town.council.events.reversed().prefix { $0.tick == town.elapsed }
            for event in events {
                if event.kind == .answer {
                    precondition(event.headline.contains(event.note))
                    gallery.question = town
                }
                if event.choice != nil { decisions += 1 }
            }
            guard let memory = town.council.outlook, let change = memory.changes.last, change.tick != previous else { continue }
            sources.insert(change.source)
            precondition(memory.profile(change.resident.id)?.score(change.value) == change.after)
            precondition(change.headline.contains("\(change.before) → \(change.after)"))
            let before = journal.lines
            journal.hold()
            let lines = JournalLiveLine.reflections(town)
            journal.receive(reflections: lines)
            precondition(journal.lines == before && journal.waiting)
            journal.follow()
            precondition(Set(journal.lines.map(\.id)).count == journal.lines.count)
            var bookmark = JournalCommunityBookmark()
            bookmark.views(of: change.resident)
            precondition(bookmark.page == .views && bookmark.resident == change.resident.id)
            guard cards.last?.source == .views && cards.last?.tick == change.tick else { continue }
            precondition(cards.last == FeedChange.views(change) && FeedChange.recent(town).last == cards.last)
            precondition(FeedDrawing.lines(change.headline).allSatisfy {
                CTLineGetTypographicBounds($0, nil, nil, nil) <= FeedDrawing.lineWidth + 1
            })
            visible += 1
            let recent = memory.changes.filter { $0.resident == change.resident }
            let rank = Set(recent.map(\.source)).count * 4 + recent.count + (change.teacher == nil ? 0 : 2)
            if rank > score && cards.count == 2 {
                score = rank
                gallery.views = town
            }
        }
        print("Personal, social and institutional changes", sources.map(\.rawValue).sorted(), "· visible", visible)
        print("Decisions", decisions, "· pending offer", gallery.offer != nil, "· fresh ballot", gallery.terms != nil,
              "· answered question", gallery.question != nil, "· public lessons", town.council.outlook?.archive.count ?? 0)
        precondition(sources.count == 3 && gallery.views != nil && visible > 0)
        precondition(gallery.offer != nil && gallery.terms != nil && gallery.question != nil)
        precondition(town.council.outlook?.archive.isEmpty == false)
        precondition(town.valid && town.council.outlook?.changes.count == 40)
        let saved = try JSONEncoder().encode(town)
        let loaded = try JSONDecoder().decode(VillageState.self, from: saved)
        precondition(loaded.valid && loaded == town)
        precondition(FeedChange.recent(loaded) == FeedChange.recent(town))
        precondition(JournalLiveLine.reflections(loaded) == JournalLiveLine.reflections(town))
        return gallery
    }
}
