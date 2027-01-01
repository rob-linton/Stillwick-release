/// Build one account from retained public decisions and recorded effects.
/// The promise ID survives changes of time, street and delivery person.
struct JournalDecisionTrail {
    struct Step {
        let tick: Int
        let title, text, mark: String
        var decision: CognitionRecord?
        var alternatives: [String] = []
        var setback = false
        // At the same time, a blocker comes first, a reply second and a
        // change to the timetable third. Learning follows settlement.
        enum Order: Int { case obstacle, negotiation, calendar, lesson }
        var order: Order = .calendar
    }

    let item: SocialCommitment
    let steps: [Step]
    let turns: [NegotiationTurn]
    let headline: String?
    var updated: Int { max(item.updated, turns.last?.tick ?? item.updated) }

    init(_ item: SocialCommitment, book: JournalBook) {
        let state = book.state
        let events = state.social.events.filter { $0.id == item.id }
        let changes = state.social.turns.filter { $0.id == item.id }
        let records = state.reflections.filter { record in
            guard record.kind != .civic, record.kind != .council else { return false }
            return record.agreement == item.id || record.tick == item.id || record.tick == item.agreement ||
                (record.tick == item.updated && item.status == .declined &&
                 record.actor == item.partner && record.partner == item.actor)
        }
        self.item = item
        turns = changes
        if let outcome = events.last, !outcome.status.open {
            headline = book.summary(of: outcome)
        } else if let helper = item.helper {
            let price = item.fee == 1 ? " for one coin on delivery" : ""
            headline = "\(book.socialName(helper)) agreed to supply the food\(price)."
        } else if let blocker = item.blocker {
            headline = "The plan changed because \(blocker.text)."
        } else {
            headline = nil
        }
        var timeline = [Step]()
        for event in events {
            let row = records.first { $0.tick == event.tick && $0.kind != .negotiation }
            let title = event.terms?.confirmed == event.tick ? "Revised plan" :
                event.blocker != nil && event.status == .deferred ? "Obstacle" : event.status.label
            timeline.append(Step(tick: event.tick, title: title, text: book.summary(of: event),
                                 mark: event.status.symbol, decision: row,
                                 alternatives: row?.considered?.filter { $0 != row?.stance }.map(\.phrase) ?? [],
                                 setback: event.blocker != nil,
                                 order: event.blocker != nil && event.blocker != .withdrawal ? .obstacle : .calendar))
        }
        for turn in changes {
            let row = records.first { $0.tick == turn.tick && $0.agreement == item.id }
            let options = turn.choices.filter { $0 != turn.stance }.map { option in
                option == .withdraw && turn.helper != nil && turn.stance != .delegate ?
                    "decline the substitution" : option.phrase
            }
            timeline.append(Step(tick: turn.tick, title: turn.stage, text: turn.decisionText(book.socialName),
                                 mark: "arrow.left.arrow.right", decision: row, alternatives: options, order: .negotiation))
        }

        for lesson in state.social.learning.history where Self.matches(lesson, events: events, turns: changes) {
            timeline.append(Step(tick: lesson.tick, title: "Learning",
                                 text: lesson.lesson(for: book.socialName(lesson.actor)), mark: "leaf", order: .lesson))
        }
        steps = timeline.sorted { ($0.tick, $0.order.rawValue) < ($1.tick, $1.order.rawValue) }
    }

    private static func matches(_ lesson: LearningEvent, events: [CommitmentEvent], turns: [NegotiationTurn]) -> Bool {
        guard let other = lesson.partner else { return false }
        func pair(_ a: Int, _ b: Int) -> Bool {
            (lesson.actor == a && other == b) || (lesson.actor == b && other == a)
        }
        let start = lesson.tick - SocialLedger.half
        if lesson.reason == .repair {
            return turns.contains {
                $0.stance == .forgive && $0.tick >= start && $0.tick < lesson.tick && pair($0.actor, $0.partner)
            }
        }
        return events.contains { event in
            if event.status == .kept && event.tick == lesson.tick {
                let delivery = event.kind == .share && event.fee == 0 && [.give, .receive, .support].contains(lesson.reason)
                return pair(event.helper ?? event.actor, event.partner) && (lesson.reason == .cooperation || delivery)
            }
            guard event.status == .broken, lesson.reason == .disappointment,
                  pair(event.actor, event.partner) else { return false }
            return event.blocker == .withdrawal ? event.tick >= start && event.tick < lesson.tick : event.tick == lesson.tick
        }
    }
}

private extension NegotiationTurn {
    var stage: String {
        switch stance {
        case .reschedule, .relocate, .shorten: return "Counteroffer"
        case .delegate: return "Request for help"
        case .acceptTask: return "Volunteer"
        case .requestFee: return "Price proposed"
        case .payFee: return "Price agreed"
        case .agree: return "Consent"
        case .apologise: return "Apology"
        case .forgive: return "Reconciliation"
        case .withdraw: return helper == nil ? "Withdrawal" : "Refusal"
        default: return "Reply"
        }
    }
}

extension JournalBook {
    func councilDecision(_ record: CognitionRecord) -> CouncilEvent? {
        guard record.kind == .council else { return nil }
        return state.council.events.last {
            $0.tick == record.tick && $0.actor.id == record.actor && $0.choice != nil && $0.source == record.model
        }
    }

    /// Refusing a substitution and cancelling a visit are different acts
    /// even though both use the withdrawal stance.
    func reflectionText(_ record: CognitionRecord) -> String? {
        if let event = councilDecision(record) { return event.headline }
        if record.kind == .civic, let event = state.collective.events.last(where: {
            $0.id == record.agreement && $0.tick == record.tick && $0.actor.id == record.actor && $0.choice != nil
        }) {
            return event.headline
        }
        if record.kind == .negotiation, let turn = state.social.turns.last(where: {
            $0.id == record.agreement && $0.tick == record.tick
        }) {
            return turn.decisionText(in: state.lineage)
        }
        return record.text(in: state.lineage)
    }

    func summary(of event: CommitmentEvent) -> String {
        event.summary(first: socialName(event.actor), second: socialName(event.partner), supplier: event.helper.map(socialName))
    }
}
