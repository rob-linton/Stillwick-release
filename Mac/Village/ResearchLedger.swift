/// A forecast is made before the outcome, separately from the vote. It
/// covers the public target of a trial. Support alone is not a prediction.
struct TargetEstimate: Codable, Equatable {
    let resident: PlacePerson
    let supported, expected: Bool
    let confidence: Int
}

struct ResearchProfile: Codable, Equatable {
    let resident: PlacePerson
    var attempts = 0, correct = 0
    var confidence = 60
}

struct PersonalJudgement: Codable, Equatable {
    let tick: Int
    let resident: PlacePerson
    let policy: CouncilPolicy
    let supported, expected, correct: Bool
    let before, after: Int
    var text: String {
        let result = expected == correct ? "met" : "missed"
        return "\(resident.name) \(correct ? "anticipated" : "misjudged") the result. “\(policy.title)” \(result) its target. Confidence \(before) → \(after)."
    }
}

/// Compact facts remain usable after the original sponsor leaves. The
/// archive is public. Individual forecasts and notes stay with the resident.
struct HistoricalFinding: Codable, Equatable {
    let tick, id: Int
    let sponsor: PlacePerson
    let policy: CouncilPolicy
    let condition: CouncilCondition?
    let success: Bool
    let closed, jobs, shortages, transfers: Int
    let early: Bool
    var text: String {
        let name = policy.title + (condition.map { " + " + $0.title } ?? "")
        if early { return "\(name) ended before the scheduled review. No complete result." }
        return "\(name) \(success ? "met" : "missed") its goal. Closed site half-hours \(closed), completed jobs \(jobs), household shortfalls \(shortages), repeat payments \(transfers)."
    }
    private enum CodingKeys: String, CodingKey {
        case tick = "t", id = "i", sponsor = "s", policy = "p", condition = "c", success = "r"
        case closed = "h", jobs = "j", shortages = "f", transfers = "m", early = "e"
    }
}

struct ResearchUpdate: Codable, Equatable {
    let tick: Int
    let title, text: String
}

struct ResearchLedger: Codable, Equatable {
    var lessons = [HistoricalFinding]()
    var judgements = [PersonalJudgement]()
    var people = [ResearchProfile]()
    var events = [ResearchUpdate]()
    var estimates = [TargetEstimate]()
    var term: Int?
    var comparisons = [AlternativeTrial]()
    var errors = [CalibrationSample]()

    mutating func publish(_ tick: Int, _ title: String, _ text: String) {
        guard !events.suffix(5).contains(where: { $0.tick == tick && $0.title == title }) else { return }
        var line = text
        if line.utf8.count > 120 {
            while line.utf8.count > 117 { line.removeLast() }
            if let last = line.lastIndex(of: " ") { line = String(line[..<last]) }
            line += "…"
        }
        if events.count == 24 { events.removeFirst() }
        events.append(ResearchUpdate(tick: tick, title: title, text: line))
    }

    func profile(_ id: Int) -> ResearchProfile? { people.first { $0.resident.id == id } }

    func records(for policy: CouncilPolicy?) -> [HistoricalFinding] {
        Array(lessons.lazy.reversed().filter { !$0.early && (policy == nil || $0.policy == policy) }.prefix(12))
    }
}

struct ResearchProgress: Equatable, Codable, Sendable {
    let phase: String
    let days, records: Int
    var valid: Bool {
        Self.stages.contains(phase) && [0, 30].contains(days) && (0...12).contains(records)
    }
    static let stages = ["Comparing paths", "Stress testing", "Resident", "Analyst", "Critic",
                         "Historian", "Forecaster", "Reviewer", "Decision"]
}
