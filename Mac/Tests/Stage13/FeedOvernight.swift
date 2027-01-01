import Foundation

extension FeedChecks {
    /// A real search on a disposable village. Keep the timing and banner
    /// together, including the reflection already in the preceding row.
    static func overnight(_ opening: VillageState) -> (cards: [FeedChange], reading: AIReading) {
        let streets = District([.market, .east])
        var town = opening
        var trace = FeedTrace()
        _ = trace.read(town)
        for _ in 0..<37 {
            town.advance(NeighbourShift.midpoint, streets: streets)
            _ = trace.read(town)
        }
        precondition(town.date.hour == 0 && town.date.minute == 30)
        var agent = VillageAgent(town, streets: streets)
        agent.start(0, streets: streets)
        let worker = TeaWorker(planning: true, permitted: { true })
        precondition(!worker.sample(&agent, now: 0) && worker.working)
        let end = Date(timeIntervalSinceNow: 10)
        while worker.working && Date() < end {
            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.002))
        }
        precondition(!worker.working && worker.sample(&agent, now: 6))
        let reading = worker.performance.reading
        precondition(reading.futures > 0)
        town = agent.state
        town.advance(NeighbourShift.midpoint, streets: streets)
        let cards = trace.read(town)
        precondition(cards.count == 2 && town.valid)
        print("Overnight planning", reading.futureCountText!, reading.lastText!, cards.map(\.text))
        return (cards, reading)
    }
}
