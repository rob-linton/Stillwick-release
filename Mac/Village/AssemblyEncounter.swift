/// Pin the named exchange, including the offered wording. A later tally
/// may change, but the document already in someone's hand must not.
struct AssemblyEncounter: Codable, Equatable {
    enum Kind: String, Codable, CaseIterable {
        case debate, amendment, evidence, lesson
    }

    let kind: Kind
    let motion: Int?
    let choice: CouncilChoice?
    let condition: CouncilCondition?

    var occasion: AssemblyCall.Occasion {
        kind == .lesson || kind == .amendment ? .petition : .council
    }

    static let lesson = Self(kind: .lesson, motion: nil, choice: nil, condition: nil)

    static func reading(_ event: CouncilEvent) -> Self? {
        let kind: Kind
        switch event.kind {
        case .amendment where event.condition != nil && event.choice != nil: kind = .amendment
        case .question, .answer: kind = .evidence
        case .abstention: kind = .debate
        case .argument where event.changed || [.oppose, .retain, .reject].contains(event.choice):
            kind = .debate
        default: return nil
        }
        return Self(kind: kind, motion: event.id, choice: event.choice, condition: event.condition)
    }

    func matches(_ call: AssemblyCall, in council: VillageCouncil) -> Bool {
        guard call.occasion == occasion, call.cast.count >= 2 else { return false }
        if kind == .lesson {
            guard self == .lesson, council.mode.usesHistory, call.dissenters.isEmpty else { return false }
            return council.outlook?.changes.contains {
                $0.source == .social && $0.tick == call.event && $0.policy == call.policy &&
                    $0.teacher?.id == call.cast[0] && $0.resident.id == call.cast[1]
            } == true
        }
        guard kind != .amendment || council.mode.usesAmendments else { return false }
        return council.mode.usesPersuasion && council.events.contains {
            $0.tick == call.event && $0.policy == call.policy && $0.actor.id == call.cast[0] &&
                $0.partner == call.cast[1] && Self.reading($0) == self
        }
    }
}

extension VillageCouncil {
    /// Prefer returning the document to its mover or examining the actual
    /// answer to the question. No substitute speakers or surrogate pupils.
    func encounter(_ fresh: [CouncilEvent], at tick: Int, on street: Visit,
                   free: [Int]) -> AssemblyCall? {
        let open = mode.usesPersuasion ? fresh.filter { event in
            free.contains(event.actor.id) && event.partner.map(free.contains) == true
        } : []
        func booking(_ event: CouncilEvent) -> AssemblyCall? {
            guard let detail = AssemblyEncounter.reading(event) else { return nil }
            return appointment(for: event, at: tick, on: street, free: free, encounter: detail)
        }
        if mode.usesAmendments, let proposal = open.first(where: { $0.kind == .amendment }),
           let call = booking(proposal) { return call }
        if let facts = open.first(where: { $0.kind == .answer }) ?? open.first(where: { $0.kind == .question }),
           let call = booking(facts) { return call }

        if mode.usesHistory, let changes = outlook?.changes {
            for lesson in changes.reversed() where lesson.source == .social {
                guard lesson.tick > (lastAssemblyEvent ?? -1), lesson.tick < tick,
                      tick - lesson.tick <= SocialLedger.day, let mentor = lesson.teacher,
                      mentor.id != lesson.resident.id, free.contains(mentor.id),
                      free.contains(lesson.resident.id) else { continue }
                return AssemblyCall(occasion: .petition, street: street, start: tick, event: lesson.tick,
                                    cast: [mentor.id, lesson.resident.id], policy: lesson.policy,
                                    dissenters: [], encounter: .lesson)
            }
        }
        for event in open where event.kind == .argument || event.kind == .abstention {
            if let call = booking(event) { return call }
        }
        return nil
    }
}
