import Foundation

/// The seed and identity still determine a resident's starting point.
/// Keep subsequent evidence separate so a new holder of a trade starts fresh.
enum LearnedQuality: String, CaseIterable, Codable {
    case generosity, caution, sociability, ambition, curiosity, loyalty

    var title: String { rawValue.capitalized }

    func rating(_ traits: MindTraits) -> Int {
        switch self {
        case .generosity: return traits.generosity
        case .caution: return traits.caution
        case .sociability: return traits.sociability
        case .ambition: return traits.ambition
        case .curiosity: return traits.curiosity
        case .loyalty: return traits.loyalty
        }
    }
}

struct PersonalityDevelopment: Codable, Equatable {
    let actor: Int
    // Stored in LearnedQuality order. Each group of six observations
    // worth of evidence earns a single point. Weaker events count less.
    private var steps = [Int](repeating: 0, count: LearnedQuality.allCases.count)
    private static let threshold = 6
    private static let maximum = 20 * threshold

    init(_ actor: Int) { self.actor = actor }

    func valid(_ mind: ResidentMind) -> Bool {
        guard steps.count == LearnedQuality.allCases.count, mind.person == actor else { return false }
        return zip(LearnedQuality.allCases, steps).allSatisfy { trait, value in
            (-Self.maximum...Self.maximum).contains(value) &&
                (0...100 * Self.threshold).contains(trait.rating(mind.traits) * Self.threshold + value)
        }
    }

    func adapted(_ base: MindTraits) -> MindTraits {
        func new(_ quality: LearnedQuality) -> Int {
            quality.rating(base) + steps[LearnedQuality.allCases.firstIndex(of: quality)!] / Self.threshold
        }
        return MindTraits(generosity: new(.generosity), sociability: new(.sociability), curiosity: new(.curiosity),
                          loyalty: new(.loyalty), caution: new(.caution), ambition: new(.ambition))
    }

    /// A turn in the other direction first offsets accumulated evidence.
    /// No hidden debt or credit continues to build at either limit.
    mutating func learn(_ reason: LearningReason, mind: ResidentMind, partner: Int?,
                        at tick: Int, growing: Bool) -> LearningEvent? {
        let quality = reason.quality
        let initial = quality.rating(mind.traits)
        let i = LearnedQuality.allCases.firstIndex(of: quality)!
        let before = initial + steps[i] / Self.threshold
        let evidence = reason.weight(for: mind, growing: growing)
        let limit = min(Self.maximum, (100 - initial) * Self.threshold)
        let floor = max(-Self.maximum, -initial * Self.threshold)
        steps[i] = min(limit, max(floor, steps[i] + evidence))
        let after = initial + steps[i] / Self.threshold
        guard before != after else { return nil }
        return LearningEvent(actor: actor, tick: tick, partner: partner, reason: reason,
                             quality: quality, before: before, after: after)
    }
}
