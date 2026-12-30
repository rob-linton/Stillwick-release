/// Each offer is compared with the same baker staying at the counter.
/// The trained pairwise logit has no option identity or position input.
struct HelpFeatures: Equatable, Sendable {
    let delivery, bare, stranded, kindness, repeated, missed, familiar, thin, emptyBin: Double

    static let counter = Self(delivery: 0, bare: 0, stranded: 0, kindness: 0, repeated: 0,
                              missed: 0, familiar: 0, thin: 0, emptyBin: 0)

    var score: Double {
        let inputs = [delivery, bare, stranded, kindness, repeated, missed, familiar, thin, emptyBin]
        guard inputs.count == HelpWeights.coefficients.count, inputs.allSatisfy({ (0...1).contains($0) })
        else { return .nan }
        return zip(inputs, HelpWeights.coefficients).reduce(0) { $0 + $1.0 * $1.1 }
    }

    static func rank(_ offers: [Self]) -> Int? {
        guard (2...4).contains(offers.count), !Task.isCancelled else { return nil }
        let scores = offers.map(\.score)
        guard scores.allSatisfy(\.isFinite), let best = scores.max(),
              scores.filter({ $0 == best }).count == 1 else { return nil }
        return scores.firstIndex(of: best)
    }
}
