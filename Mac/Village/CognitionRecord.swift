import Foundation

/// One personal judgement, independent of the village's appointment ledger.
/// Store a closed vocabulary and a reference to evidence, never an MLX draft.
struct CognitionRecord: Codable, Equatable, Sendable {
    static let limit = 48
    static let horizon = 2 * ThoughtRecord.day
    let village: UUID
    let tick, actor: Int
    let partner: Int?
    let kind: CognitionKind
    let evidence: CognitionEvidence?
    let stance: CognitionStance
    let aim: MindAim
    let model: String
    // A public sentence, generated from a fresh cache. No private draft.
    var line: String? = nil
    var agreement: Int? = nil
    var civicRevision: Int? = nil
    var considered: [CognitionStance]? = nil
    var argument: PolicyArgument? = nil
    var policyEvidence: PolicyEvidence? = nil

    private enum CodingKeys: String, CodingKey {
        case village = "v", tick = "t", actor = "a", partner = "p", kind = "k"
        case evidence = "e", stance = "s", aim = "i", model = "m", line = "q", agreement = "d", civicRevision = "r", considered = "c", policyEvidence = "u", argument = "g"
    }

    var wireValid: Bool {
        let ids = 0..<24_000_000_000_018 // maximum nextID in LineageChecks
        guard (0...1_000_000_000_000).contains(tick), ids.contains(actor),
              partner.map({ ids.contains($0) && $0 != actor }) ?? true,
              LanguageReading.models.contains(model), kind.stances.contains(stance) else { return false }
        guard (kind == .negotiation || kind.isPublicDecision) == (agreement != nil),
              (kind.isPublicDecision) == (civicRevision != nil) else { return false }
        if argument != nil && stance != .councilSupport && stance != .councilOppose { return false }
        if let policyEvidence, kind != .council || !policyEvidence.valid { return false }
        if let considered {
            guard kind.isConversation || kind.isPublicDecision, (2...9).contains(considered.count),
                  considered.contains(stance), Set(considered).count == considered.count,
                  considered.allSatisfy(kind.stances.contains) else { return false }
        }
        if let line {
            guard kind.isConversation, partner != nil, DialogueCue.accepts(line, for: stance) else { return false }
            if kind == .negotiation && !DialogueCue.consistent(line, with: stance) { return false }
        }
        let night = kind == .consolidation || kind == .tomorrow
        guard night == NightReflection.isNight(VillageDate(ticks: tick)) else { return false }
        if let evidence {
            guard evidence.tick > 0, evidence.tick <= tick, evidence.tick.isMultiple(of: NeighbourShift.midpoint),
                  tick - evidence.tick < ThoughtRecord.day else { return false }
            if !night && tick - evidence.tick >= SocialReasoning.window(for: evidence.kind) { return false }
        }
        switch kind {
        case .civic, .council:
            guard let agreement, let civicRevision, agreement > 0, agreement <= tick + 1,
                  (0...tick).contains(civicRevision), considered != nil else { return false }
            return evidence == nil && line == nil
        case .negotiation:
            guard let agreement, agreement >= 0, agreement < tick, considered != nil else { return false }
            return partner != nil && evidence == nil
        case .initiative, .response: return partner != nil && evidence == nil
        case .exchange, .reply:
            return partner != nil && evidence?.social == true
        case .consolidation:
            guard let evidence, evidence.tick >= NightReflection.firstMemory(at: tick) else { return false }
            switch evidence.kind {
            case .shortage, .loss: return partner == nil
            case .place: return true
            default: return partner != nil
            }
        case .setback: return evidence?.kind == .setback && partner == nil
        case .loss: return evidence?.kind == .loss && partner == nil
        case .household: return partner == nil && (evidence == nil || evidence?.kind == .shortage)
        case .purpose, .tomorrow: return partner == nil && evidence == nil
        }
    }

    func valid(in state: VillageState) -> Bool {
        // People can leave and memory traces can fade or be refreshed.
        wireValid && village == state.village && tick <= state.elapsed && actor < state.lineage.nextID &&
            (partner.map { $0 < state.lineage.nextID } ?? true)
    }

    // Both displays must have had a full relay window before a new
    // acknowledgement replaces this one. Never ask one actor twice.
    static let spacing = 2 * VillageClock.rate + 1
    static let maximumPerSlot = 3

    static func validHistory(in state: VillageState) -> Bool {
        guard state.reflections.count <= limit else { return false }
        var last = -1
        var seen = Set<Int>()
        for record in state.reflections {
            guard record.tick > last, record.valid(in: state) else { return false }
            if last < 0 || record.tick / NeighbourShift.midpoint != last / NeighbourShift.midpoint {
                seen.removeAll(keepingCapacity: true)
            } else if !state.social.adaptive || record.tick - last < spacing {
                return false
            }
            guard seen.insert(record.actor).inserted, seen.count <= maximumPerSlot else { return false }
            last = record.tick
        }
        return true
    }

    static func available(_ revision: Int, in state: VillageState, at tick: Int? = nil,
                          actor: Int? = nil, preparing: Bool = false) -> Bool {
        let start = revision * NeighbourShift.midpoint
        guard let last = state.reflections.last, last.tick >= start else { return true }
        let delay = preparing ? VillageClock.rate / 2 : spacing
        guard state.social.adaptive, last.tick < start + NeighbourShift.midpoint,
              (tick ?? state.elapsed) - last.tick >= delay else { return false }
        var count = 0
        for row in state.reflections.reversed() {
            if row.tick < start { break }
            count += 1
            if count >= maximumPerSlot || actor == row.actor { return false }
        }
        return true
    }
}

struct CognitionEvidence: Codable, Equatable, Sendable {
    let tick: Int
    let kind: MindExperience

    init(_ memory: MindMemory) {
        tick = memory.tick
        kind = memory.kind
    }

    var social: Bool {
        switch kind {
        case .received, .gave, .company, .rivalry, .fulfilled, .lesson, .place: return true
        case .setback, .loss, .promise, .shortage: return false
        }
    }
}
