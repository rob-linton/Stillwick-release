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
    let dialogue: DialogueCue?
    let turn: Int
    let forecast: AgreementForecast?
    let agreement: Int?
    let policyStudy: PolicyStudy?
    let civicForecast: CivicForecast?
    private let civicRevision: Int?
    private let initiative: Bool
    private let village: UUID
    private let revision: Int
    private let evidence: CognitionEvidence?
    private let stances: [CognitionStance]
    private let previous: Int

    static func candidates(in state: VillageState, initiative: Bool = true, preparing: Bool = false) -> [Self] {
        guard CognitionRecord.available(state.neighbourhood.revision, in: state, preparing: preparing) else { return [] }
        return state.minds.residents.compactMap { Self($0, in: state, initiative: initiative) }.sorted {
            if $0.priority != $1.priority { return $0.priority > $1.priority }
            if $0.previous != $1.previous { return $0.previous < $1.previous }
            return $0.actor < $1.actor
        }
    }

    private init?(_ mind: ResidentMind, in state: VillageState, initiative: Bool) {
        guard CognitionRecord.available(state.neighbourhood.revision, in: state, actor: mind.person, preparing: true),
              let resident = state.lineage.person(mind.person),
              let issue = CognitionIssue.next(for: mind, in: state, initiative: initiative),
              issue.civic?.admissible(at: state.elapsed) != false else { return nil }
        self.initiative = initiative
        actor = mind.person
        partner = issue.partner
        kind = issue.kind
        evidence = issue.evidence
        agreement = issue.negotiation?.id ?? issue.civic?.id ?? issue.council?.id
        civicRevision = issue.civic?.revision ?? issue.council?.revision
        village = state.village
        revision = state.neighbourhood.revision
        turn = state.reflections.reversed().prefix { $0.tick / NeighbourShift.midpoint == state.neighbourhood.revision }.count
        previous = state.reflections.last { $0.actor == mind.person }?.tick ?? -1
        let age = revision - previous / NeighbourShift.midpoint
        let penalty = previous < 0 || kind == .negotiation || kind == .reply || kind == .response ? 0 : max(0, 5 - age) * 8
        priority = issue.priority - penalty
        stances = issue.choices(for: resident, day: state.lineage.day)
        options = stances.map(\.phrase)
        forecast = initiative ? AgreementForecast(issue, choices: stances, actor: actor, in: state) : nil
        policyStudy = issue.council.map { PolicyStudy($0, in: state) }
        civicForecast = issue.civic.map { CivicForecast($0, actor: mind.person, in: state) }
        dialogue = initiative ? DialogueCue(issue: issue, voice: state.social.adapted(mind), choices: stances,
                                            actor: mind.person, in: state) : nil
        context = ResidentContext.describe(resident, mind: mind, issue: issue, in: state)
    }

    /// Reject obsolete or foreign prompts even if the new menu happens
    /// to have the same number of entries.
    func makeRecord(in state: VillageState, choice: Int, aim: MindAim, model: String, line: String? = nil,
                    policyEvidence: PolicyEvidence? = nil, argument: PolicyArgument? = nil) -> CognitionRecord? {
        guard state.village == village, state.neighbourhood.revision == revision,
              CognitionRecord.available(revision, in: state, actor: actor),
              stances.indices.contains(choice), LanguageReading.models.contains(model),
              let mind = state.minds.mind(actor), Self(mind, in: state, initiative: initiative) == self else { return nil }
        if argument != nil && policyStudy?.debates.contains(choice) != true { return nil }
        if let policyEvidence, !policyEvidence.valid || policyEvidence.rows.map(\.policy) != policyStudy?.options {
            return nil
        }
        let speech = line.flatMap {
            dialogue?.grounded($0, for: stances[choice], choice: choice, aim: aim) == true ? $0 : nil
        }
        return CognitionRecord(village: village, tick: state.elapsed, actor: actor, partner: partner, kind: kind,
                               evidence: evidence, stance: stances[choice], aim: aim, model: model, line: speech,
                               agreement: agreement, civicRevision: civicRevision,
                               considered: kind.isConversation || kind.isPublicDecision ? stances : nil,
                               argument: argument, policyEvidence: policyEvidence)
    }
}

struct CognitionIssue {
    let kind: CognitionKind
    let priority: Int
    var partner: Int?
    var evidence: CognitionEvidence?
    var signal: CognitionStance?
    var canOffer = true
    var negotiation: NegotiationIssue?
    var civic: CollectiveIssue?
    var council: CouncilIssue?

    func choices(for person: Villager, day: Int) -> [CognitionStance] {
        if let council { return council.choices.map(\.stance) }
        if let civic { return civic.choices.map(\.stance) }
        if let negotiation { return negotiation.choices }
        if person.stage(on: day).grown {
            return canOffer ? kind.stances : kind.stances.filter { $0 != .offer }
        }
        return kind.stances.filter { ![.supply, .offer, .returnHelp, .support].contains($0) }
    }

    static func next(for mind: ResidentMind, in state: VillageState, initiative: Bool = true, proactive: Bool = true) -> Self? {
        guard let person = state.lineage.person(mind.person), person.stage(on: state.lineage.day) != .infant,
              let home = state.homes.account(for: mind.person) else { return nil }
        // Reserve a position for this decision before ranking. At capacity,
        // replay after insertion sees exactly the same earlier judgements.
        let prior = state.reflections.suffix(CognitionRecord.limit - (state.social.adaptive ? 1 : 0)).filter { $0.actor == mind.person }
        if NightReflection.isNight(state.date) {
            return NightReflection.next(for: mind, prior: prior, in: state)
        }
        if initiative, proactive, state.social.adaptive,
           let issue = state.social.negotiation(for: mind.person, in: state),
           (2...9).contains(issue.choices.count), Set(issue.choices).count == issue.choices.count,
           issue.choices.allSatisfy(CognitionKind.negotiation.stances.contains) {
            return Self(kind: .negotiation, priority: issue.priority, partner: issue.partner, negotiation: issue)
        }
        if initiative, let pending = state.social.pendingResponse(for: mind.person, in: state) {
            return Self(kind: .response, priority: 112, partner: pending.actor, signal: pending.stance)
        }
        let reviewed = prior.contains { VillageDate(ticks: $0.tick).day == state.date.day &&
            ($0.kind == .purpose || $0.kind == .household) }
        var events = SocialReasoning.issues(for: mind, prior: prior, in: state, initiative: initiative)
        if initiative, proactive, let project = publicWork(for: mind.person, in: state) {
            events.append(project)
        }
        if initiative, proactive, state.social.adaptive, let motion = state.council.issue(for: mind.person, in: state),
           (2...9).contains(motion.choices.count), Set(motion.choices).count == motion.choices.count {
            events.append(Self(kind: .council, priority: motion.priority,
                               partner: motion.partner == mind.person ? nil : motion.partner, council: motion))
        }
        // A resident with a personal reason can approach a neighbour even if
        // the timetable hasn't offered a meeting. Direct replies come first.
        if initiative, proactive, let other = state.social.initiative(for: mind.person, in: state) {
            events.append(Self(kind: .initiative, priority: 48 + mind.urgency, partner: other,
                               canOffer: state.homes.canGive(from: mind.person, to: other)))
        }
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
    func admissible(in state: VillageState, initiative: Bool = true) -> Bool {
        if tick / NeighbourShift.midpoint == state.neighbourhood.revision {
            guard let mind = state.minds.mind(actor), let person = state.lineage.person(actor),
                  let issue = CognitionIssue.next(for: mind, in: state, initiative: initiative) else { return false }
            if let argument, argument.statement(in: state.council, stance: stance) == nil { return false }
            if let policyEvidence {
                guard let council = issue.council,
                      policyEvidence.rows.map(\.policy) == PolicyStudy(council, in: state).options else { return false }
            }
            let options = issue.choices(for: person, day: state.lineage.day)
            return (issue.negotiation?.id ?? issue.civic?.id ?? issue.council?.id) == agreement &&
                (issue.civic?.revision ?? issue.council?.revision) == civicRevision && issue.civic?.admissible(at: tick) != false &&
                (considered == nil || considered == options) &&
                issue.kind == kind && issue.evidence == evidence && issue.partner == partner &&
                options.contains(stance)
        }
        if kind == .negotiation || kind.isPublicDecision { return false }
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
