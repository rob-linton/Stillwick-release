import Foundation

/// A single renewal carries a closed set of indices. The reader reconstructs
/// the action, parties and evidence from its own copy of the *same* menu.
struct LanguageDecision: Equatable, Sendable {
    let revision: Int
    let label: Int
    let visit: Int?
    let aim: MindAim
    let model: String
    let changed: Bool

    // Disjoint from the overnight mask and historical invitation ranges.
    private static let base = 50_000_000_000_000_000
    private static let stride = 9 * 6 * 5 * 2 * 2

    var signal: Int? {
        guard (1...(1_000_000_000_000 / NeighbourShift.midpoint)).contains(revision),
              (0..<9).contains(label), visit.map({ (0..<5).contains($0) }) ?? true,
              let purpose = MindAim.allCases.firstIndex(of: aim),
              let engine = LanguageReading.models.firstIndex(of: model) else { return nil }
        let choice = label * 6 + (visit ?? -1) + 1
        let bits = ((choice * 5 + purpose) * 2 + engine) * 2 + (changed ? 1 : 0)
        return Self.base + revision * Self.stride + bits
    }

    static func read(_ code: Int) -> Self? {
        guard code >= base else { return nil }
        let revision = (code - base) / stride, bits = (code - base) % stride
        let slot = bits / 20 % 6
        let decision = Self(revision: revision, label: bits / 120, visit: slot == 0 ? nil : slot - 1,
                            aim: MindAim.allCases[bits / 4 % 5], model: LanguageReading.models[bits / 2 % 2],
                            changed: bits % 2 != 0)
        return decision.signal == code ? decision : nil
    }

    func record(_ menu: VillageDecision, in state: VillageState) -> ThoughtRecord? {
        guard revision == state.neighbourhood.revision, signal != nil,
              let brief = ThoughtBrief(menu, state: state, previous: state.thoughts),
              brief.options.indices.contains(label) else { return nil }
        if visit != nil {
            guard case .tea = menu else { return nil }
        }
        let record = ThoughtRecord(tick: revision * NeighbourShift.midpoint, actor: brief.actors[label],
                                   partner: brief.partners[label], action: brief.options[label],
                                   evidence: brief.evidence[label], aim: aim, model: model, changed: changed)
        return record.valid(in: state) ? record : nil
    }
}
