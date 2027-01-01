import Foundation

extension FeedChecks {
    struct MeterFrame {
        let reading: AIReading
        let trace: FeedGPUTrace
    }

    /// Exercise the real asynchronous planner on a disposable village.
    /// Only the admission predicate and the passage of village time are simulated.
    static func checkPlanning(preview: Bool) -> ([FeedChange], AIPerformance, [MeterFrame]) {
        func permitted(_ idle: Double, allowed: Bool = true, nominal: Bool = true, load: Double = 0.4,
                       saver: Bool = true) -> Bool {
            TeaWorker.Conditions(allowed: allowed, nominal: nominal, idle: idle, load: load)
                .admits(activeSaver: saver)
        }
        precondition(!permitted(1.99) && permitted(2) && !permitted(2, saver: false))
        precondition(permitted(120, saver: false) && !permitted(120, allowed: false))
        precondition(!permitted(120, nominal: false) && !permitted(120, load: 0.85))
        precondition(!permitted(.nan) && !permitted(120, load: .nan))

        let streets = District([.market, .east])
        var state = VillageState(seed: 71, streets: streets)
        state.useStage22Policy()
        state.setPace(.generations)
        state.advance(25 * NeighbourShift.midpoint, streets: streets)
        for _ in 0..<10 {
            if let tea = TeaRequest(state), TeaWorker.rank(tea.options) != nil { break }
            state.advance(48 * NeighbourShift.midpoint, streets: streets)
        }
        var agent = VillageAgent(state, streets: streets)
        agent.start(0, streets: streets)
        var frames = [MeterFrame]()
        var history = FeedGPUTrace()
        func capture(_ worker: TeaWorker) {
            let reading = worker.saverReading(agent.state)
            history.receive(reading.gpu)
            frames.append(MeterFrame(reading: reading, trace: history))
        }
        func wait(_ worker: TeaWorker, recording: Bool = false) {
            let end = Date(timeIntervalSinceNow: 10)
            var next = Date()
            while worker.working && Date() < end {
                if recording && Date() >= next {
                    capture(worker)
                    next = Date(timeIntervalSinceNow: 0.5)
                }
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.002))
            }
            precondition(!worker.working && worker.performance.count == 0)
        }
        let cancelled = TeaWorker(planning: true, permitted: { true })
        precondition(!cancelled.sample(&agent, now: 0) && cancelled.working)
        cancelled.stop()
        wait(cancelled)
        precondition(!cancelled.sample(&agent, now: 0.8) && agent.state == state)

        let worker = TeaWorker(planning: true, meter: preview ? IntentionMeter() : nil, permitted: { true })
        precondition(!worker.sample(&agent, now: 0) && worker.working)
        wait(worker, recording: preview)
        precondition(agent.state == state && worker.sample(&agent, now: 0.8))
        let measured = worker.performance
        let reading = measured.reading
        precondition(measured.count == 1 && reading.futures > 0 && reading.futures <= VillageForecast.maximum)
        if preview {
            capture(worker)
            worker.stop()
            print("Meter samples", frames.map { $0.reading.liveFutures }, "futures so far,",
                  history.times, "µs of GPU time per batch")
        }
        let packet = UUID().uuidString + ".1." + reading.performanceToken!
        precondition(SceneSignal(.performance, object: packet)?.reading == reading)
        precondition(agent.state.elapsed == state.elapsed && agent.state.valid)
        var trace = FeedTrace()
        precondition(trace.read(agent.state).allSatisfy { $0.source == .learning || $0.source == .views })
        for second in 1...30 {
            agent.update(Double(second))
            _ = trace.read(agent.state)
        }
        let cards = trace.read(agent.state)
        precondition(cards.count == 2 && cards.first?.source == .choice && cards.last?.source == .effect)
        print("Planner", reading.futureCountText!, measured.lastText!, cards.map(\.text))
        return (cards, measured, frames)
    }
}
