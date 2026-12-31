/// The owner measures model time independently of the Metal forecast.
/// Use only its latest sample, including the age of the previous run.
struct CognitionDisplay {
    let focus: String
    let count: String
    let activity: String

    init(_ sample: CognitionTelemetry, live: Bool) {
        let reason = sample.status.isEmpty ? "Waiting" : sample.status
        if live {
            focus = sample.subject.isEmpty ? reason : sample.subject
        } else if let age = sample.ageSeconds {
            let elapsed = age < 60 ? "\(age)s" : age < 3600 ? "\(age / 60)m" : "\(age / 3600)h"
            focus = "Last run \(elapsed) ago · " + reason
        } else {
            focus = reason
        }
        let runs = sample.runs == 1 ? "1 run" : "\(sample.runs) runs"
        count = "\(sample.pending) queued · \(runs) today"
        activity = "LLM active \(sample.activePercent)% of last 60s"
    }
}
