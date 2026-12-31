/// All measures are aggregates. Identity sets below exist only for a single
/// offline replay, including when its production state is reloaded daily.
struct AdaptationMeasures: Codable, Equatable {
    var revisedRatings = [String: Int]()
    var livingChanged = 0, totalAbsoluteChange = 0
    var matchingTraitPairs = 0, divergingTraitPairs = 0
    var initiallyIsolatedDays = 0, includedDays = 0
    var residentDays = 0, shortDays = 0, deficitPortions = 0
    var prolongedShortages = 0, recoveredShortages = 0
    var giftsCoveringNeed = 0, giftsFromSavers = 0
}

struct AdaptationTrace {
    var counts = AdaptationMeasures()
    private var isolated = Set<Int>()
    private var included = Set<Int>()
    private var streak = [Int: Int]()

    mutating func beginDay(_ line: Lineage) {
        // Use yesterday's relationships. Today's invitations cannot
        // retrospectively disqualify someone from the isolated group.
        let ids = Set(line.people.filter { $0.stage(on: line.day).grown }.map(\.id))
        isolated = ids
        for edge in NetworkMeasures.edges(line, adults: ids) {
            isolated.remove(edge.a)
            isolated.remove(edge.b)
        }
        included.removeAll(keepingCapacity: true)
    }

    mutating func endDay() {
        counts.initiallyIsolatedDays += isolated.count
        counts.includedDays += included.count
    }

    /// A person enters a prolonged shortage once on their third
    /// consecutive short day. Count a recovery only while still present.
    mutating func sample(_ accounts: [HouseAccount]) {
        var next = [Int: Int]()
        for home in accounts {
            counts.deficitPortions += home.need
            counts.residentDays += home.members.count
            for id in home.members {
                let prior = streak[id] ?? 0
                if home.need > 0 {
                    counts.shortDays += 1
                    next[id] = prior + 1
                    if prior == 2 { counts.prolongedShortages += 1 }
                } else if prior >= 3 {
                    counts.recoveredShortages += 1
                }
            }
        }
        streak = next
    }

    mutating func observe(_ state: VillageState) {
        if state.date.hour == 6 && state.date.minute == 30 { sample(state.homes.accounts) }
        if let story = state.stories.history.last, story.tick == state.elapsed, story.kind != .rivalry {
            included.formUnion(isolated.intersection(story.cast))
        }
        for gift in state.homes.transfers where gift.tick == state.elapsed && gift.kind == .gift && gift.coins == 0 {
            if let home = state.homes.account(for: gift.to), home.spare == 0 { counts.giftsCoveringNeed += 1 }
            if let home = state.homes.account(for: gift.from), home.coins >= 4 * home.members.count {
                counts.giftsFromSavers += 1
            }
        }
        for event in state.social.learning.history.reversed() {
            guard event.tick == state.elapsed else { break }
            counts.revisedRatings[event.reason.rawValue, default: 0] += 1
        }
    }

    mutating func finish(_ state: VillageState) {
        var peers = [LearnedQuality: [Int: [Int]]]()
        for mind in state.minds.residents {
            let now = state.social.adapted(mind)
            if now != mind.traits { counts.livingChanged += 1 }
            for quality in LearnedQuality.allCases {
                let base = quality.rating(mind.traits)
                let rating = quality.rating(now)
                counts.totalAbsoluteChange += abs(rating - base)
                // One unordered observation per trait that both people
                // began with at exactly the same rating.
                for earlier in peers[quality]?[base] ?? [] {
                    counts.matchingTraitPairs += 1
                    if abs(earlier - rating) >= 5 { counts.divergingTraitPairs += 1 }
                }
                peers[quality, default: [:]][base, default: []].append(rating)
            }
        }
    }
}

extension HouseholdEconomy {
    /// Temporary disruption of private reserves in disposable villages.
    /// Return coins to the wage pool and portions to the cumulative
    /// returned stock. Ordinary wages, the market and relief still run.
    mutating func studyShortage() {
        for i in accounts.indices {
            fund += accounts[i].coins
            accounts[i].coins = 0
            returned += accounts[i].portions
            accounts[i].portions = 0
        }
    }
}
