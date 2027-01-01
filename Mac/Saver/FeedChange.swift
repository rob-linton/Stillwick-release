/// The saver shows applied model choices and their consequences. The
/// companion keeps the full chronological journal.
struct FeedChange: Equatable {
    enum Source: String {
        case choice = "AI decision"
        case effect = "State change"
        case learning = "Mind update"
        case forecast = "AI forecast"
        case plan = "Local plan"
        case reflection = "AI reflection"
        case commitment = "Commitment"
        case negotiation = "Negotiation"
        case project = "Shared project"
        case council = "Council"
        case councilModel = "Council AI"
        case views = "Civic views"
        case inquiry = "Inquiry"
        case research = "Research"

        var priority: Int {
            switch self {
            case .inquiry: return 7
            case .research: return 6
            case .commitment: return 5
            case .negotiation: return 4
            case .council, .councilModel: return 3
            case .project: return 2
            case .plan: return 1
            case .views: return -1
            default: return 0
            }
        }
    }
    let tick: Int
    let source: Source
    let text: String
    let caption: String

    init(_ tick: Int, _ source: Source, _ text: String, caption: String? = nil) {
        self.caption = caption ?? source.rawValue
        self.tick = tick
        self.source = source
        self.text = text
    }

    static func localPlan(_ record: ThoughtRecord) -> Self {
        Self(record.tick, .plan, "Next  ·  \(record.action)\nFollow-up  ·  \(record.aim.title)")
    }

    static func reflection(_ record: CognitionRecord, in line: Lineage) -> Self? {
        record.text(in: line).map { Self(record.tick, .reflection, $0) }
    }

    static func commitment(_ event: CommitmentEvent, in line: Lineage) -> Self? {
        event.shortSummary(in: line).map { Self(event.tick, .commitment, $0) }
    }

    static func negotiation(_ turn: NegotiationTurn, in line: Lineage) -> Self? {
        turn.decisionText(in: line).map { Self(turn.tick, .negotiation, $0) }
    }

    /// A pledge and its settlement are separate facts. An entirely
    /// rule-driven project belongs in the journal alone.
    static func project(_ event: CollectiveEvent) -> Self? {
        event.hasModel ? Self(event.tick, .project, event.headline) : nil
    }

    /// Only an accepted language-model choice earns the AI heading.
    /// An election result or policy review belongs to the whole village.
    static func council(_ event: CouncilEvent) -> Self? {
        if event.choice != nil {
            guard LanguageReading.models.contains(event.source) else { return nil }
            return Self(event.tick, .councilModel, event.headline)
        }
        return event.hasModel ? Self(event.tick, .council, event.headline) : nil
    }

    static func lesson(_ event: LearningEvent, in line: Lineage) -> Self? {
        line.person(event.actor).map { Self(event.tick, .learning, event.lesson(for: $0.name)) }
    }

    static func views(_ change: BeliefChange) -> Self {
        Self(change.tick, .views, change.headline)
    }
}

/// A reflection or plan can arrive between village revisions. The
/// appointment itself still needs separate evidence.
struct FeedTrace {
    private var prior: VillageState?
    private(set) var cards = [FeedChange]()

    mutating func read(_ state: VillageState) -> [FeedChange] {
        let revision = state.neighbourhood.revision
        if let prior, prior.village == state.village, state.elapsed >= prior.elapsed {
            let step = revision - prior.neighbourhood.revision
            if step == 0 || step == 1 {
                // Ticks increase strictly, including when the retained
                // record count stops growing. Compare only the tails.
                let latest = state.thoughts.last
                let newPlan = latest?.tick != prior.thoughts.last?.tick
                let newReflection = state.reflections.last?.tick != prior.reflections.last?.tick
                let changed = state.social.events.last != prior.social.events.last
                let negotiated = state.social.turns.last?.tick != prior.social.turns.last?.tick
                let proposal = state.collective.events.last != prior.collective.events.last
                let council = state.council.events.last != prior.council.events.last
                let seen = prior.council.outlook?.changes.last?.tick
                let views = seen != state.council.outlook?.changes.last?.tick
                let research = state.council.research?.events.last != prior.council.research?.events.last
                let inquiry = state.council.inquiries?.events.last != prior.council.inquiries?.events.last
                if step == 0 && !research && !inquiry &&
                    !newPlan && !newReflection && !changed && !negotiated && !proposal && !council && !views { return cards }
                if views, let changes = state.council.outlook?.changes {
                    for change in changes.suffix(2) where change.tick > (seen ?? -1) {
                        append(.views(change))
                    }
                }
                let tick = revision * NeighbourShift.midpoint
                if step == 1 && latest?.tick != tick {
                    let entry = FeedChange.decision(state, at: tick)
                        ?? FeedChange.effect(state, since: prior, at: tick)
                        ?? FeedChange.progress(state, at: tick)
                        ?? FeedChange.learning(state, at: tick)
                    if let entry { append(entry) }
                }
                if newReflection {
                    let seen = prior.reflections.last?.tick ?? -1
                    for record in state.reflections.suffix(2) where record.tick > seen {
                        if let row = FeedChange.reflection(record, in: state.lineage) { append(row) }
                    }
                }
                if newPlan, let latest { append(.localPlan(latest)) }
                if proposal {
                    let unseen = state.collective.events.reversed().prefix { $0 != prior.collective.events.last }
                    for event in unseen.reversed() {
                        if let row = FeedChange.project(event) { append(row) }
                    }
                }
                if negotiated {
                    let seen = prior.social.turns.last?.tick ?? -1
                    for turn in state.social.turns.suffix(2) where turn.tick > seen {
                        if let row = FeedChange.negotiation(turn, in: state.lineage) { append(row) }
                    }
                }
                if changed {
                    // A delayed decision can predate the most recent frame.
                    // Find the previous tail even when several statuses at
                    // the same tick pushed older records out of the ledger.
                    let unseen = state.social.events.reversed().prefix { $0 != prior.social.events.last }
                    for item in unseen.reversed() {
                        if let row = FeedChange.commitment(item, in: state.lineage) { append(row) }
                    }
                }
                if council {
                    let unseen = state.council.events.reversed().prefix { $0 != prior.council.events.last }
                    for event in unseen.reversed() {
                        if let row = FeedChange.council(event) { append(row) }
                    }
                }
                if research, let events = state.council.research?.events {
                    let unseen = events.reversed().prefix { $0 != prior.council.research?.events.last }
                    for update in unseen.reversed() { append(.research(update)) }
                }
                if inquiry, let events = state.council.inquiries?.events {
                    let unseen = events.reversed().prefix { $0 != prior.council.inquiries?.events.last }
                    for event in unseen.reversed() { append(.inquiry(event)) }
                }
                self.prior = state
                return cards
            }
        }
        // Reopen from retained evidence. Do not subtract across a gap or
        // use a later household balance as the result of an older choice.
        cards = FeedChange.recent(state)
        prior = state
        return cards
    }

    private mutating func append(_ row: FeedChange) {
        if let index = cards.firstIndex(where: { $0.tick == row.tick }) {
            if row.source.priority >= cards[index].source.priority {
                cards[index] = row
            }
            return
        }
        cards.append(row)
        cards.sort { $0.tick < $1.tick }
        if cards.count > 2 { cards.removeFirst() }
    }
}

extension FeedChange {
    static func recent(_ state: VillageState) -> [Self] {
        // Later evidence at the same tick takes precedence. Keep only
        // the two newest distinct timestamps, even during a cold start.
        var rows = [Int: Self]()
        func add(_ row: Self?) {
            guard let row, row.tick <= state.elapsed else { return }
            rows[row.tick] = row
            if rows.count > 2, let oldest = rows.keys.min() { rows.removeValue(forKey: oldest) }
        }
        for event in state.social.learning.history.reversed() {
            if rows.count == 2, let oldest = rows.keys.min(), event.tick <= oldest { break }
            if rows[event.tick] == nil { add(lesson(event, in: state.lineage)) }
        }
        for entry in state.post.log { add(progress(state, entry)) }
        for goal in state.post.goals where goal.learned { add(ambition(goal, state.lineage)) }
        for event in state.stories.history where event.learned { add(encounter(event, state.lineage)) }
        let current = state.neighbourhood.revision * NeighbourShift.midpoint
        let opening = current - current % NeighbourShift.duration
        add(decision(state, at: opening))
        for record in state.reflections.reversed() {
            if rows.count == 2, let oldest = rows.keys.min(), record.tick < oldest { break }
            add(reflection(record, in: state.lineage))
        }
        for plan in state.thoughts.suffix(2) { add(localPlan(plan)) }
        for event in state.collective.events { add(project(event)) }
        for event in state.council.events { add(council(event)) }
        for turn in state.social.turns.suffix(2) { add(negotiation(turn, in: state.lineage)) }
        for event in state.social.events {
            add(commitment(event, in: state.lineage))
        }
        if let changes = state.council.outlook?.changes {
            for change in changes.suffix(2) where rows[change.tick] == nil { add(.views(change)) }
        }
        for update in state.council.research?.events ?? [] { add(.research(update)) }
        for event in state.council.inquiries?.events ?? [] { add(.inquiry(event)) }
        return rows.values.sorted { $0.tick < $1.tick }
    }
}
