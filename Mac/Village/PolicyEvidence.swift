/// A compact public comparison from one completed MLX request. Never
/// consulted for spending, eligibility or vote counts. The first row is
/// always the current rule. Rows describe alternatives, not actual events.
struct PolicyEvidence: Codable, Equatable, Sendable {
    struct Row: Codable, Equatable, Sendable {
        let policy: CouncilPolicy?
        let closed, finished, strained: Int
        private enum CodingKeys: String, CodingKey {
            case policy = "p", closed = "c", finished = "f", strained = "s"
        }
        var valid: Bool {
            (0...1152).contains(closed) && (0...30).contains(finished) && (0...262144).contains(strained)
        }
        var caption: String {
            let name = policy?.title ?? "Ordinary queue"
            let hours = closed.isMultiple(of: 2) ? String(closed / 2) : "\(closed / 2).5"
            let jobs = finished == 1 ? "1 job" : "\(finished) jobs"
            return "\(name) · \(hours) closed site-hours, \(jobs), \((strained * 100 + 131072) / 262144)% strained"
        }
    }
    let rows: [Row]

    init?(paths: [PolicyPath], totals: [[Int]]) {
        guard totals.count == paths.count else { return nil }
        var values = [Row]()
        for (path, result) in zip(paths, totals) {
            guard result.count == 3, (0...262144).contains(result[0]),
                  (0...377487360).contains(result[2]) else { return nil }
            values.append(Row(policy: path.rule, closed: path.days.reduce(0) { $0 + $1.closed },
                              finished: path.days.reduce(0) { $0 + $1.finished }, strained: result[1]))
        }
        rows = values
        if !valid { return nil }
    }

    var valid: Bool {
        (2...5).contains(rows.count) && rows.allSatisfy(\.valid) && Set(rows.map(\.policy)).count == rows.count
    }
    var summary: String {
        "Three-day projection · current first. Household strain in 262,144 stress cases per rule.\n" +
            rows.map(\.caption).joined(separator: "\n")
    }
}
