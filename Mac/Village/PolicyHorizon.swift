/// Compact per-horizon facts. No personal financial data in the relay.
struct PolicyHorizon: Codable, Equatable, Sendable {
    let days, closed, finished, struggling, strained, cases: Int
    private enum CodingKeys: String, CodingKey {
        case days = "d", closed = "c", finished = "f", struggling = "h", strained = "s", cases = "n"
    }
    var valid: Bool {
        [3, 7, 14].contains(days) && (0...384 * days).contains(closed) &&
        (0...10 * days).contains(finished) && (0...64).contains(struggling) &&
        [262144, 524288, 1048576].contains(cases) && (0...cases).contains(strained)
    }
}
