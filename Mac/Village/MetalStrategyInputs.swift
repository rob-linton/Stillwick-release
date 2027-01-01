/// Two naturally aligned vectors shared with Metal.
struct MetalStrategyInput: Equatable {
    let factors: SIMD4<Float>  // cooperation, uncertainty, reserve, priority
    let terms: SIMD4<Float>    // expense, caution, progress, provision

    init?(_ offer: MindChoice.Opportunity, in town: VillageState) {
        guard let mind = town.minds.mind(offer.actor),
              let home = town.homes.account(for: offer.actor) else { return nil }
        let intent = mind.intention
        let continuing = intent.progress < 100 && intent.kind == offer.aim &&
            (intent.target == nil || intent.target == offer.other)
        let progress = continuing ? intent.progress : 0
        let belief = MindChoice.Estimate(offer.other.flatMap { mind.belief(about: $0) })
        let mean = offer.other == nil ? 0.85 : 0.25 + 0.70 * belief.trust
        let width = offer.other == nil ? 0 : min(0.35 * (1 - belief.confidence), mean - 0.25, 0.95 - mean)
        let cushion = max(0, home.coins + home.portions - home.members.count - home.suppers)
        let reserve = min(1, Double(cushion) / Double(max(1, 2 * home.members.count)))
        let expense = Double(offer.price + (offer.portion ? 1 : 0)) / Double(max(1, cushion))
        factors = SIMD4(Float(mean), Float(max(0, width)), Float(reserve), Float(mind.priority(offer.aim)))
        terms = SIMD4(Float(min(1, expense)), Float(mind.traits.caution) / 100,
                      Float(progress) / 25, offer.aim == .provide ? 1 : 0)
    }

    /// Marginal completion probability and marginal risk of an unprotected
    /// season. Each count is a signed difference across matched worlds.
    func value(completions: Int, exposures: Int) -> Double {
        (0.65 * Double(factors.w) * Double(completions) -
         0.35 * Double(terms.y) * Double(exposures)) / Double(MetalStrategy.pairs)
    }
}

struct MetalStrategyBatch {
    static let capacity = 16
    let rows: [MetalStrategyInput]
    let mapping: [[Int]]
    let context: SIMD2<UInt32>   // random seed and season

    init?(_ plan: VillageForecast) {
        var rows = [MetalStrategyInput](), mapping = [[Int]]()
        for choice in plan.choices {
            var indices = [Int]()
            for offer in MindChoice.opportunities(plan.menu, choice, in: plan.initial) {
                guard let row = MetalStrategyInput(offer, in: plan.initial) else { return nil }
                if let index = rows.firstIndex(of: row) {
                    indices.append(index)
                } else {
                    indices.append(rows.count)
                    rows.append(row)
                }
            }
            guard !indices.isEmpty else { return nil }
            mapping.append(indices)
        }
        guard (2...Self.capacity).contains(rows.count) else { return nil }
        self.rows = rows
        self.mapping = mapping
        context = SIMD2(GPUIntentions.seed(plan.initial, batch: 0) ^ 0xd3a2646c,
                        UInt32(plan.initial.lineage.day / 90 % 4))
    }

    /// Tea and evening visits are separately valued, each contributing
    /// half of a joint option. Every choice gets the same maximum weight.
    func adjustments(_ values: [Double]) -> [Double] {
        let scores = mapping.map { indices in
            indices.reduce(0.0) { $0 + values[$1] } / Double(indices.count)
        }
        let mean = scores.reduce(0, +) / Double(scores.count)
        return scores.map { min(0.5, max(-0.5, $0 - mean)) }
    }
}
