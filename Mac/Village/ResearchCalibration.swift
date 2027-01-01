/// Signed error retains the direction of a miss. This is a future planning
/// allowance. Never rewrite the original prediction or the observed data.
struct CalibrationSample: Codable, Equatable {
    let tick: Int
    let policy: CouncilPolicy
    let days, closed, jobs: Int
    var text: String {
        let access = closed == 0 ? "Closures matched" : "\(abs(closed)) \(closed > 0 ? "more" : "fewer") closed site half-hour\(abs(closed) == 1 ? "" : "s")"
        let work = jobs == 0 ? "jobs matched" : "\(abs(jobs)) \(jobs > 0 ? "more" : "fewer") job\(abs(jobs) == 1 ? "" : "s")"
        return "\(policy.title) · \(days) days. \(access), \(work)."
    }
}

extension ResearchLedger {
    mutating func measure(_ forecasts: [ForecastReview], tick: Int) {
        for trial in forecasts where !trial.readings.isEmpty {
            let i = trial.readings.count - 1
            let observed = trial.readings[i], p = trial.predictions[i]
            let half = NeighbourShift.midpoint
            guard tick / half == trial.tick / half + p.days * 48 + 1 else { continue }
            let error = CalibrationSample(tick: tick, policy: trial.policy, days: p.days,
                                          closed: observed.closed - p.closed, jobs: observed.jobs - p.finished)
            if errors.count == 48 { errors.removeFirst() }
            errors.append(error)
            publish(tick, "Forecast review", error.text)
        }
    }

    func correction(_ rule: CouncilPolicy?, days: Int) -> Int {
        guard let rule else { return 0 }
        let prior = errors.reversed().lazy.filter { $0.policy == rule && $0.days == days }.prefix(6)
        return min(days * 48, max(-days * 48, prior.reduce(0) { $0 + $1.closed } / (2 + prior.count)))
    }

    func weight(_ rule: CouncilPolicy, for id: Int) -> Int {
        let votes = judgements.suffix(24).filter { $0.resident.id == id && $0.policy == rule }
        let learned = votes.reduce(0) { $0 + ($1.expected == $1.correct ? 3 : -4) }
        let archive = records(for: rule).reduce(0) { $0 + ($1.success ? 1 : -1) }
        let past = comparisons.suffix(8).filter { $0.first(rule)?.wear == 3 && $0.first(rule)?.id != $0.selected }.count
        let bias = correction(rule, days: 3) / 12
        return min(14, max(-14, learned + archive + 2 * past - bias))
    }

    func brief(for id: Int, policy: CouncilPolicy?) -> String {
        var lines = [String]()
        if let profile = profile(id), profile.attempts > 0 {
            lines.append("Your trial predictions matched \(profile.correct)/\(profile.attempts). Confidence \(profile.confidence)/100.")
            if let item = judgements.last(where: { $0.resident.id == id }) { lines.append(item.text) }
        }
        let cases = records(for: policy)
        if !cases.isEmpty {
            let wins = cases.filter(\.success).count
            lines.append("Of \(cases.count) comparable reviews, \(wins) met target. Oldest sampled. " + cases.last!.text)
        }
        if let alternate = comparisons.last(where: { $0.changed }) {
            let lead = alternate.first(policy)?.place.title ?? "unresolved"
            lines.append("Replaying a contested order. \(alternate.text) Test priority led with \(lead).")
        }
        if let miss = errors.last(where: { policy == nil || $0.policy == policy }) {
            lines.append("Previous error. " + miss.text)
        }
        return lines.joined(separator: "\n")
    }
}
