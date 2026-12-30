/// One feasible guest, as known to the host. Features are fractions in
/// 0...1. Neither the option label nor the order of the guests is an input.
struct TeaFeatures: Equatable, Sendable {
    let affection, trust, familiarity: Double
    let gratitude, hardship, mentorship: Double
    let rivalry, attraction, metToday: Double
    let recentTea, longAbsence: Double
    let outgoing, generous, curious: Double
}

/// The village chooses when to invite someone and which guests are free.
/// This network only compares memories within one such invitation.
enum TeaRanker {
    static let version = TeaWeights.version

    static func score(_ features: TeaFeatures) -> Double {
        let f = features
        // Clip before centering. Missing fractions contribute no evidence.
        let input = [f.affection, f.trust, f.familiarity, f.gratitude, f.hardship,
                     f.mentorship, f.rivalry, f.attraction, f.metToday, f.recentTea,
                     f.longAbsence, f.outgoing, f.generous, f.curious].map {
            ($0.isNaN ? 0 : min(1, max(0, $0))) - 0.5
        }
        // Each row has 14 incoming weights, a bias and one outgoing weight.
        // Compare the totals only between guests of the same host.
        var sum = 0.0
        for row in TeaWeights.rows {
            var z = row[input.count]
            for (i, value) in input.enumerated() {
                z += value * row[i]
            }
            let activation = z / (1 + z*z).squareRoot()
            sum += activation * row[input.count + 1]
        }
        return sum
    }
}
