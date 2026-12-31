import Foundation

/// Elapsed time of ranking and planning attempts that finished in the last
/// minute, including rejected work. Retain only monotonic times and durations.
/// A decision window can open at most once per 15 seconds of playback.
struct AIWorkload {
    private var samples: [(end: TimeInterval, duration: TimeInterval)] = []

    mutating func record(seconds: TimeInterval, finished: TimeInterval) {
        guard finished.isFinite, seconds.isFinite, seconds > 0 else { return }
        samples.removeAll { finished - $0.end >= 60 }
        samples.append((finished, min(60, seconds)))
    }

    /// Only charge the overlap at the end of the proposed window. For
    /// serial work, previously occupied time leaves the window at most
    /// as fast as the new request enters it.
    func overlap(endingAt end: TimeInterval) -> TimeInterval {
        samples.reduce(0) { sum, item in
            sum + max(0, min(end, item.end) - max(end - 60, item.end - item.duration))
        }
    }

    func microseconds(at now: TimeInterval) -> Int {
        var seconds = 0.0
        for sample in samples where (0..<60).contains(now - sample.end) {
            seconds += sample.duration
        }
        return Int((min(60, seconds) * 1_000_000).rounded())
    }
}
