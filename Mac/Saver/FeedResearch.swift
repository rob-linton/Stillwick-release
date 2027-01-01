extension FeedChange {
    /// These are committed public facts. A check may have happened
    /// autonomously or after deliberation, so neither implies an LLM run.
    static func inquiry(_ event: InquiryEvent) -> Self {
        let copy: String
        switch event.kind {
        case .assessment:
            copy = event.note
        case .lesson, .outcome:
            let first = event.note.prefix { $0 != "." }
            copy = "\(event.actor.name)  ·  \(first)." + (event.kind == .outcome ? " " + event.policy.title : "")
        case .finding:
            if let before = event.before, let after = event.after {
                copy = "\(event.actor.name)  ·  \(event.note) \(event.subject.title) \(before) → \(after)."
            } else {
                copy = event.summary
            }
        default:
            copy = event.summary
        }
        return Self(event.tick, .inquiry, copy, caption: event.kind.title)
    }

    static func research(_ update: ResearchUpdate) -> Self {
        Self(update.tick, .research, update.text, caption: update.title)
    }
}
