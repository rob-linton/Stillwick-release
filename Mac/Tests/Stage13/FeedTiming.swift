import Foundation

/// Use actual worker timings in the gallery. Only this disposable replay
/// bypasses power and input admission. Waiting on the main run loop and
/// fast-forwarding the timetable both occur outside the timed interval.
@MainActor
enum FeedTiming {
    static func replay(days: Int) -> AIPerformance {
        let streets = District([.market, .east])
        var town = VillageState(seed: 71, streets: streets)
        town.setPace(.generations)
        let worker = TeaWorker(permitted: { true })
        var samples = [Int]()
        for _ in 0..<(days * 48) {
            town.advance(NeighbourShift.midpoint, streets: streets)
            var agent = VillageAgent(town, streets: streets)
            agent.start(0, streets: streets)
            precondition(!worker.sample(&agent, now: 0))
            guard worker.working else { continue }
            let deadline = Date(timeIntervalSinceNow: 4)
            while worker.working && Date() < deadline {
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.002))
            }
            precondition(!worker.working && worker.performance.count == samples.count)
            if worker.sample(&agent, now: 0.5) {
                samples.append(worker.performance.reading.microseconds!)
                town = agent.state
            }
            precondition(worker.performance.count == samples.count)
        }
        let result = worker.performance
        precondition(town.valid && !samples.isEmpty)
        samples.sort()
        let median = samples[(samples.count - 1) / 2]
        let p95 = samples[(samples.count * 95 - 1) / 100]
        print("Local ranking across", days, "days,", samples.count, "accepted decisions.",
              "Median", median, "µs, p95", p95, "µs, mean", result.meanText!, "last", result.lastText!)
        return result
    }

    static func checks() {
        var off = AIPerformance(enabled: false)
        off.record(seconds: 0.001)
        precondition(off.lastText == nil && off.meanText == nil && off.count == 0)
        var stats = AIPerformance()
        for invalid: Double in [-1, .nan, .infinity, 0.101] { stats.record(seconds: invalid) }
        precondition(stats.lastText == nil && stats.meanText == nil && stats.count == 0)
        stats.record(seconds: 0.0000007)
        precondition(stats.lastText == "<1 µs")
        stats.record(seconds: 0.0000193)
        precondition(stats.lastText == "19 µs" && stats.meanText == "10 µs")
        stats.record(seconds: 0.0015)
        precondition(stats.lastText == "1.50 ms" && stats.count == 3)

        let token = UUID().uuidString + "."
        for value in [0, 1, 2, 3, 990, 100002] {
            let packet = SceneSignal(.performance, object: token + "1.\(value)")!
            precondition(packet.reading?.signal == value && packet.invitation == nil)
        }
        for value in ["0.1", "1", "01.2", "1.-1", "1.03", "1.100003", "1.2.0"] {
            precondition(SceneSignal(.performance, object: token + value) == nil)
        }
    }
}
