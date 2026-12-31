/// These summaries are advice. No count can authorise a vote or a payment.
struct PolicyEvidence: Codable, Equatable, Sendable {
    struct Row: Codable, Equatable, Sendable {
        let policy: CouncilPolicy?
        let closed, finished, strained: Int
        var condition: CouncilCondition? = nil
        var horizons: [PolicyHorizon]? = nil

        private enum CodingKeys: String, CodingKey {
            case policy = "p", closed = "c", finished = "f", strained = "s", condition = "a", horizons = "h"
        }
        var cases: Int { horizons?.first?.cases ?? 262144 }
        var valid: Bool {
            guard [262144, 524288, 1048576].contains(cases),
                  (0...1152).contains(closed), (0...30).contains(finished), (0...cases).contains(strained),
                  condition == nil || policy != nil else { return false }
            guard let horizons else { return condition == nil }
            return horizons.map(\.days) == [3, 7, 14] && horizons.allSatisfy { $0.valid && $0.cases == cases } &&
                horizons[0].closed == closed && horizons[0].finished == finished && horizons[0].strained == strained &&
                zip(horizons, horizons.dropFirst()).allSatisfy {
                    $0.closed <= $1.closed && $0.finished <= $1.finished && $0.strained <= $1.strained
                }
        }
        var caption: String {
            let name = (policy?.title ?? "Ordinary queue") + (condition.map { " + " + $0.title } ?? "")
            let hours = closed.isMultiple(of: 2) ? String(closed / 2) : "\(closed / 2).5"
            let jobs = finished == 1 ? "1 job" : "\(finished) jobs"
            return "\(name) · \(hours) closed site-hours, \(jobs), \((strained * 100 + cases / 2) / cases)% strained"
        }
    }
    let rows: [Row]

    init?(paths: [PolicyPath], totals: [[Int]]) {
        guard totals.count == paths.count else { return nil }
        var values = [Row]()
        for (path, result) in zip(paths, totals) {
            let base = path.days.prefix(3)
            let closed = base.reduce(0) { $0 + $1.closed }, jobs = base.reduce(0) { $0 + $1.finished }
            if path.days.count == 14 {
                // One coupled stress grid observed at three horizons.
                guard result.count == 10, [262144, 524288, 1048576].contains(result[0]) else { return nil }
                let cases = result[0]
                var windows = [PolicyHorizon]()
                for (i, days) in [3, 7, 14].enumerated() {
                    let prefix = path.days.prefix(days)
                    guard (0...cases).contains(result[1 + i*3]),
                          (0...(480 * days * cases)).contains(result[3 + i*3]) else { return nil }
                    windows.append(.init(days: days, closed: prefix.reduce(0) { $0 + $1.closed },
                                         finished: prefix.reduce(0) { $0 + $1.finished },
                                         struggling: path.days[days - 1].struggling,
                                         strained: result[2 + i*3], cases: cases))
                }
                values.append(.init(policy: path.rule, closed: closed, finished: jobs, strained: result[2],
                                    condition: path.condition, horizons: windows))
            } else {
                guard result.count == 3, (0...262144).contains(result[0]),
                      (0...377487360).contains(result[2]), path.condition == nil else { return nil }
                values.append(.init(policy: path.rule, closed: closed, finished: jobs, strained: result[1]))
            }
        }
        rows = values
        if !valid { return nil }
    }
    var comparisons: Int { rows.reduce(0) { $0 + $1.cases } }
    var valid: Bool {
        (2...5).contains(rows.count) && rows.allSatisfy { $0.valid && $0.cases == rows.first?.cases &&
            ($0.horizons == nil) == (rows.first?.horizons == nil) } &&
        rows.indices.allSatisfy { i in !rows.prefix(i).contains {
            $0.policy == rows[i].policy && $0.condition == rows[i].condition
        } }
    }
    var summary: String {
        "Three-day projection · current first. Household strain in \(rows.first?.cases ?? 0) stress cases per rule.\n" +
            rows.map(\.caption).joined(separator: "\n")
    }
}
