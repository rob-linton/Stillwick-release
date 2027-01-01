/// Public cross-section at the forecast horizon. Fixed-law paths keep
/// confidence constant because they never invent future votes.
struct CommunityOutlook: Codable, Equatable, Sendable {
    let gap, trust, jobsWaiting, confidence, shortfalls: Int
    private enum CodingKeys: String, CodingKey {
        case gap = "g", trust = "t", jobsWaiting = "w", confidence = "c", shortfalls = "s"
    }

    init(_ state: VillageState, shortages: Int? = nil) {
        let balances = state.homes.accounts.map(\.coins)
        gap = (balances.max() ?? 0) - (balances.min() ?? 0)
        let ties = state.social.relationships
        trust = ties.isEmpty ? 50 : ties.reduce(0) { $0 + $1.trust } / ties.count
        jobsWaiting = state.collective.projects.filter { $0.status.active }.count
        let seats = state.council.seats
        confidence = seats.isEmpty ? 50 : seats.reduce(0) { $0 + $1.confidence } / seats.count
        let c = state.council
        shortfalls = shortages ?? (c.today.shopped ? c.today.shortages : c.history.last?.shortages ?? 0)
    }
    var valid: Bool {
        (0...1000000).contains(gap) && (0...100).contains(trust) && (0...10).contains(jobsWaiting) &&
            (0...100).contains(confidence) && (0...64).contains(shortfalls)
    }
}

extension ForecastReview {
    var findings: [String] {
        zip(predictions, readings).map { p, r in
            var line = "\(p.days) days · predicted → observed. Closed site half-hours \(p.closed) → \(r.closed), completed jobs \(p.finished) → \(r.jobs)."
            if let a = p.community, let b = r.community {
                line += " Wealth gap \(a.gap) → \(b.gap) coins, homes short \(a.shortfalls) → \(b.shortfalls), open projects \(a.jobsWaiting) → \(b.jobsWaiting), trust \(a.trust) → \(b.trust), council confidence \(a.confidence) → \(b.confidence)."
            }
            return line
        }
    }
}
