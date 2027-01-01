import Foundation

/// Monotonic request wall time for one serial MLX process. Load, idle time,
/// unrelated forecasts and concurrent CPU work are excluded. The
/// current request includes its copy simulations and Metal comparisons. Intersect intervals
/// with the last minute, including a running or interrupted request.
struct InferenceTelemetry {
    private var intervals: [(start: Double, end: Double)] = []
    private var started: Double?
    private var last: Double?
    private var day = 0
    private var runs = 0
    var task: CognitionTask?
    var comparisons: Int?
    var research: ResearchProgress?
    private var subject = ""

    mutating func begin(at now: Double, subject: String) {
        started = now
        self.subject = subject.utf8.count <= 80 ? subject : "Village planning"
        intervals.removeAll { $0.end <= now - 60 }
    }

    mutating func end(at now: Double, completedOn date: Int? = nil) {
        guard let start = started else { return }
        started = nil
        task = nil
        research = nil
        if now > start { intervals.append((start, now)) }
        guard let date else { return }
        if day != date { day = date; runs = 0 }
        runs += 1
        last = now
    }

    func snapshot(at now: Double, day: Int, status: String, pending: Int) -> CognitionTelemetry {
        let cutoff = now - 60
        var seconds = started.map { max(0, now - max($0, cutoff)) } ?? 0
        for span in intervals where span.end > cutoff {
            seconds += max(0, min(span.end, now) - max(span.start, cutoff))
        }
        return CognitionTelemetry(subject: subject, status: status, pending: pending,
                                  runs: day == self.day ? runs : 0,
                                  activePercent: min(100, Int((seconds * 100 / 60).rounded())),
                                  ageSeconds: last.map { max(0, Int(now - $0)) }, task: task, comparisons: comparisons,
                                  research: research)
    }
}
