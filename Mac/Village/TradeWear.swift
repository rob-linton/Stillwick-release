/// Count real work, including a traded delivery that filled the last
/// space. A cancelled booking wears neither the apron nor the counter.
extension TradeBook {
    static let boardLife = 8
    static let apronLife = 5
    var needsBoard: Bool { stallWear >= Self.boardLife && timber > 0 }

    mutating func wearFrom(_ order: MarketCall) {
        switch order {
        case .fruitCart, .fruit, .fish, .landing:
            stallWear += 1
            totals.counterUses += 1
        case .bake:
            apronWear += 1
            totals.batches += 1
        default: break
        }
    }
}
