import Foundation

/// Count only settled meetings and real portion transfers. Open disputes
/// and gifts become right-censored observations at the end of a replay.
struct SettlementMeasures: Codable, Equatable {
    var gifts = 0, returnedGifts = 0
    var disputes = 0, laterNonRivalMeetings = 0
    var stories = [String: Int]()
    var distinctPairs = 0
    var diversityBits: Double?

    mutating func finish() {
        let total = stories.values.reduce(0, +)
        guard total > 0 else { return }
        var entropy = 0.0
        for count in stories.values.sorted() {
            let fraction = Double(count) / Double(total)
            entropy -= fraction * log2(fraction)
        }
        diversityBits = entropy
    }
}

struct SettlementTrace {
    var counts = SettlementMeasures()
    private var partners = Set<ResidentPair>()
    private var gifts = [ResidentPair: (giver: Int, tick: Int)]()
    private var conflict = [ResidentPair: Int]()
    private static let horizon = 7 * ThoughtRecord.day

    mutating func gift(from giver: Int, to other: Int, at tick: Int) {
        let pair = ResidentPair(giver, other)
        counts.gifts += 1
        if let prior = gifts[pair], prior.giver != giver && tick - prior.tick <= Self.horizon {
            counts.returnedGifts += 1
            gifts[pair] = nil
        } else {
            gifts[pair] = (giver, tick)
        }
    }

    mutating func meeting(_ kind: StoryKind, cast: [Int], at tick: Int) {
        counts.stories[kind.rawValue, default: 0] += 1
        guard cast.count == 2 else { return }
        let pair = ResidentPair(cast[0], cast[1])
        partners.insert(pair)
        counts.distinctPairs = partners.count
        if kind == .rivalry {
            counts.disputes += 1
            conflict[pair] = tick
        } else if let prior = conflict.removeValue(forKey: pair), tick - prior <= Self.horizon {
            counts.laterNonRivalMeetings += 1
        }
    }

    mutating func observe(_ state: VillageState) {
        let tick = state.elapsed
        for transfer in state.homes.transfers where transfer.tick == tick && transfer.kind == .gift && transfer.coins == 0 {
            gift(from: transfer.from, to: transfer.to, at: tick)
        }
        if let event = state.stories.history.last, event.tick == tick {
            meeting(event.kind, cast: event.cast, at: tick)
        }
    }
}
