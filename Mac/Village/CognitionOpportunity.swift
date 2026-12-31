import Foundation

/// One resident, one point of view. A fresh half hour can change who
/// lives here, which meetings settled and which problems still exist.
struct CognitionOpportunity: Equatable, Sendable {
    let actor: Int
    let partner: Int?
    let kind: CognitionKind
    let context: String
    let options: [String]
    let priority: Int
    private let village: UUID
    private let revision: Int
    private let evidence: CognitionEvidence?
    private let stances: [CognitionStance]
    private let previous: Int

    static func candidates(in state: VillageState) -> [Self] {
        guard CognitionRecord.available(state.neighbourhood.revision, in: state) else { return [] }
        return state.minds.residents.compactMap { Self($0, in: state) }.sorted {
            if $0.priority != $1.priority { return $0.priority > $1.priority }
            if $0.previous != $1.previous { return $0.previous < $1.previous }
            return $0.actor < $1.actor
        }
    }

    private init?(_ mind: ResidentMind, in state: VillageState) {
        guard let resident = state.lineage.person(mind.person),
              let issue = CognitionIssue.next(for: mind, in: state) else { return nil }
        actor = mind.person
        partner = issue.partner
        kind = issue.kind
        evidence = issue.evidence
        village = state.village
        revision = state.neighbourhood.revision
        previous = state.reflections.last { $0.actor == mind.person }?.tick ?? -1
        let age = revision - previous / NeighbourShift.midpoint
        let penalty = previous < 0 || kind == .reply ? 0 : max(0, 5 - age) * 8
        priority = issue.priority - penalty
        stances = issue.choices(for: resident, day: state.lineage.day)
        options = stances.map(\.phrase)
        context = ResidentContext.describe(resident, mind: mind, issue: issue, in: state)
    }

    /// Reject obsolete or foreign prompts even if the new menu happens
    /// to have the same number of entries.
    func makeRecord(in state: VillageState, choice: Int, aim: MindAim, model: String) -> CognitionRecord? {
        guard state.village == village, state.neighbourhood.revision == revision,
              CognitionRecord.available(revision, in: state),
              stances.indices.contains(choice), LanguageReading.models.contains(model),
              let mind = state.minds.mind(actor), Self(mind, in: state) == self else { return nil }
        return CognitionRecord(village: village, tick: state.elapsed, actor: actor, partner: partner, kind: kind,
                               evidence: evidence, stance: stances[choice], aim: aim, model: model)
    }
}

struct CognitionIssue {
    let kind: CognitionKind
    let priority: Int
    var partner: Int?
    var evidence: CognitionEvidence?
    var signal: CognitionStance?

    func choices(for person: Villager, day: Int) -> [CognitionStance] {
        guard !person.stage(on: day).grown else { return kind.stances }
        return kind.stances.filter { ![.supply, .offer, .returnHelp, .support].contains($0) }
    }

    static func next(for mind: ResidentMind, in state: VillageState) -> Self? {
        guard let person = state.lineage.person(mind.person), person.stage(on: state.lineage.day) != .infant,
              let home = state.homes.account(for: mind.person) else { return nil }
        let prior = state.reflections.filter { $0.actor == mind.person }
        if NightReflection.isNight(state.date) {
            return NightReflection.next(for: mind, prior: prior, in: state)
        }
        let reviewed = prior.contains { VillageDate(ticks: $0.tick).day == state.date.day &&
            ($0.kind == .purpose || $0.kind == .household) }
        var events = SocialReasoning.issues(for: mind, prior: prior, in: state)
        if home.need > 0 && !reviewed {
            events.append(Self(kind: .household, priority: 86))
        }
        if let event = events.max(by: { $0.priority < $1.priority }) { return event }
        guard !reviewed else { return nil }
        let urgent = mind.urgency
        return Self(kind: .purpose, priority: 30 + urgent)
    }
}

private extension ResidentMind {
    var urgency: Int {
        min(19, intention.stalled * 3 + (emotions.worry + emotions.loneliness + emotions.frustration) / 25)
    }
}

extension CognitionRecord {
    func admissible(in state: VillageState) -> Bool {
        if tick / NeighbourShift.midpoint == state.neighbourhood.revision {
            guard let mind = state.minds.mind(actor), let person = state.lineage.person(actor),
                  let issue = CognitionIssue.next(for: mind, in: state) else { return false }
            return issue.kind == kind && issue.evidence == evidence && issue.partner == partner &&
                issue.choices(for: person, day: state.lineage.day).contains(stance)
        }
        // A late projection may already have settled the next half-hour.
        // Never ascribe the previous actor's plan to a successor.
        if let evidence, let mind = state.minds.mind(actor) {
            return mind.memories.contains {
                $0.kind == evidence.kind && ($0.tick == evidence.tick || $0.tick > tick) &&
                    (partner == nil || $0.other == partner)
            }
        }
        return true
    }
}
