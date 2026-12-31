/// A private estimate from one person's directed experience. Ratings
/// neutralise gradually when the two people have little recent contact.
struct SocialInference: Equatable {
    let caution, repair, affinity, reliability: Int

    init(tie: SocialTie?, at tick: Int) {
        guard let tie, tie.tick <= tick else {
            caution = 50
            repair = 50
            affinity = 50
            reliability = 50
            return
        }
        let days = (tick - tie.tick) / SocialLedger.day
        // Retain half the departure from neutral after seven watched days.
        func estimate(_ change: Int) -> Int {
            min(100, max(0, 50 + change * 7 / (7 + days)))
        }
        reliability = estimate(tie.reliability - 50)
        let warmth = (tie.affection + tie.trust - 100) / 2
        let history = (tie.gratitude + tie.loyalty) / 4
        affinity = estimate(warmth + history - tie.resentment)
        caution = estimate(tie.resentment + (100 - tie.trust - tie.reliability) / 2)
        // A dispute need not rule out an apology. A history of cooperation
        // gives a reason to try again. Intense resentment can outweigh it.
        repair = estimate(history + (tie.respect + tie.trust - 100) / 2 - tie.resentment / 2)
    }
}

extension SocialLedger {
    func inference(_ actor: Int, about other: Int, at tick: Int) -> SocialInference {
        let tie = relationships.last { $0.actor == actor && $0.partner == other }
        return SocialInference(tie: tie, at: tick)
    }
}
