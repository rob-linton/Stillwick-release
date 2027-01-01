import Foundation

/// Use actual worker timings in the gallery. Only this disposable replay
/// bypasses power and input admission. Waiting on the main run loop and
/// fast-forwarding the timetable both occur outside the timed interval.
@MainActor
enum FeedTiming {
    static func replay(days: Int, observe: (VillageState) -> Void) -> AIPerformance {
        let streets = District([.market, .east])
        var town = VillageState(seed: 71, streets: streets)
        town.useStage22Policy()
        town.setPace(.generations)
        let worker = TeaWorker(permitted: { true })
        var samples = [Int]()
        for _ in 0..<(days * 48) {
            town.advance(NeighbourShift.midpoint, streets: streets)
            observe(town)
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
        var window = AIWorkload()
        window.record(seconds: 0.000005, finished: 12)
        window.record(seconds: 0.000010, finished: 23)
        window.record(seconds: .infinity, finished: 24)
        precondition(window.microseconds(at: 24) == 15)
        precondition(window.microseconds(at: 72) == 10)
        precondition(window.microseconds(at: 83) == 0)
        window.record(seconds: 0.13, finished: 100)
        precondition(window.microseconds(at: 101) == 130_000)
        let scoped = SaverOverlays(journal: false, everyDisplay: false)
        precondition(scoped.onStreet(first: true) == scoped)
        let neighbour = scoped.onStreet(first: false)
        precondition(!neighbour.welcome && !neighbour.journal && !neighbour.meter)
        let shared = SaverOverlays().onStreet(first: false)
        precondition(!shared.welcome && !shared.journal && !shared.meter)
        for count in 1...3 {
            for everywhere in [false, true] {
                for welcome in [false, true] {
                    for repeatMeter in [false, true] {
                        let options = SaverOverlays(welcome: welcome, everyDisplay: everywhere,
                                                    meterEveryDisplay: repeatMeter)
                        let streets = (0..<count).map { options.onStreet(first: $0 == 0) }
                        precondition(streets.first!.meter && streets.filter(\.meter).count == (repeatMeter ? count : 1))
                        precondition(streets.filter(\.journal).count == (everywhere ? count : 1))
                        precondition(streets.filter(\.welcome).count == (welcome ? 1 : 0))
                    }
                }
            }
        }
        var off = AIPerformance(enabled: false)
        off.record(seconds: 0.001)
        precondition(off.lastText == nil && off.meanText == nil && off.count == 0)
        var stats = AIPerformance()
        for invalid: Double in [-1, .nan, .infinity, 9.000001] { stats.record(seconds: invalid) }
        precondition(stats.lastText == nil && stats.meanText == nil && stats.count == 0)
        stats.record(seconds: 0.0000007)
        precondition(stats.lastText == "<1 µs")
        stats.record(seconds: 0.0000193)
        precondition(stats.lastText == "19 µs" && stats.meanText == "10 µs")
        stats.record(seconds: 0.0015)
        precondition(stats.lastText == "1.50 ms" && stats.count == 3)
        var plans = AIPerformance()
        plans.record(seconds: 0.75, futures: 4096)
        precondition(plans.reading.futureCountText == "4096 futures" && plans.lastText == "750.00 ms")
        for invalid in [-1, 8193, Int.max] { plans.record(seconds: 0.1, futures: invalid) }
        precondition(plans.count == 1 && plans.reading.futures == 4096)
        plans.record(seconds: 0.25, futures: 1)
        precondition(plans.reading.futureCountText == "1 future" && plans.meanText == "500.00 ms")
        plans.record(seconds: 0.01)
        precondition(plans.reading.futureCountText == nil && plans.reading.futures == 0)

        let token = UUID().uuidString + "."
        for value in [0, 1, 2, 3, 990, 100002, 100003, 750002] {
            let packet = SceneSignal(.performance, object: token + "1.\(value)")!
            precondition(packet.reading?.signal == value && packet.invitation == nil)
            precondition(packet.reading?.performanceToken == String(value) && packet.reading?.futures == 0)
        }
        let full = SceneSignal(.performance, object: token + "\(UInt64.max).100002.60000000")
        precondition(full?.reading?.busyMicroseconds == 60_000_000 && full?.reading?.futures == 0)
        for busy in [0, 60_000_000] {
            for futures in [0, 1, 4096, 8192] {
                let reading = AIReading(enabled: true, microseconds: 9_000_000, busyMicroseconds: busy, futures: futures)
                let wire = token + "\(UInt64.max)." + reading.performanceToken!
                precondition(SceneSignal(.performance, object: wire)?.reading == reading)
                if futures > 0 { precondition(SceneSignal(.ack, object: wire) == nil) }
            }
        }
        precondition(AIReading(enabled: true, microseconds: Int.max).performanceToken == nil)
        precondition(AIReading(enabled: true, microseconds: nil, futures: 1).performanceToken == nil)
        for value in ["0.1", "1", "01.2", "1.-1", "1.03", "1.9000003", "1.2.0", "1.0.1",
                      "1.1.60000001", "1.1.01", "1.2.3.4", "1.2.-1", "1.0.f1", "1.1.3.f1",
                      "1.2.f0", "1.2.f01", "1.2.f-1", "1.2.f8193", "1.2.f", "1.2.f2.f2", "1.2.f2.3"] {
            precondition(SceneSignal(.performance, object: token + value) == nil)
        }
    }
}
