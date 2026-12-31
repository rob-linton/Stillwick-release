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

    private enum CodingKeys: String, CodingKey {
        case village = "v", tick = "t", actor = "a", partner = "p", kind = "k"
        case evidence = "e", stance = "s", aim = "i", model = "m", line = "q"
    }

    var wireValid: Bool {
        let ids = 0..<24_000_000_000_018 // maximum nextID in LineageChecks
        guard (0...1_000_000_000_000).contains(tick), ids.contains(actor),
              partner.map({ ids.contains($0) && $0 != actor }) ?? true,
              LanguageReading.models.contains(model), kind.stances.contains(stance) else { return false }
        if let line {
            guard kind.isConversation, partner != nil, DialogueCue.accepts(line, for: stance) else { return false }
        }
        let night = kind == .consolidation || kind == .tomorrow
        guard night == NightReflection.isNight(VillageDate(ticks: tick)) else { return false }
        if let evidence {
            guard evidence.tick > 0, evidence.tick <= tick, evidence.tick.isMultiple(of: NeighbourShift.midpoint),
                  tick - evidence.tick < ThoughtRecord.day else { return false }
            if !night && tick - evidence.tick >= SocialReasoning.window(for: evidence.kind) { return false }
        }
        switch kind {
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

    static func validHistory(in state: VillageState) -> Bool {
        var revision = -1
        guard state.reflections.count <= limit else { return false }
        for record in state.reflections {
            let slot = record.tick / NeighbourShift.midpoint
            guard slot > revision, record.valid(in: state) else { return false }
            revision = slot
        }
        return true
    }

    static func available(_ revision: Int, in state: VillageState) -> Bool {
        guard let last = state.reflections.last else { return true }
        return last.tick / NeighbourShift.midpoint < revision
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
