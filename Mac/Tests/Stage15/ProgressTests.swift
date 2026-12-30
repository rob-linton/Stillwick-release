import Foundation

/// Isolated replay. The app reads on its usual callbacks. Only this test
/// samples at a shorter interval so it can check in-flight observations.
@main enum ProgressTests {
    private static let streets = District([.market, .east])
    private static let half = NeighbourShift.midpoint

    static func main() async throws {
        var town = VillageState(seed: 71, streets: streets)
        town.setPace(.generations)
        town.advance(half, streets: streets)
        try await appointment(town)
        town.advance(36 * half, streets: streets)
        try await overnight(town)
        await incompleteRounds()
    }

    private static func appointment(_ town: VillageState) async throws {
        let menu = VillageDecision(town)!
        let (label, visit) = menu.decide(VillageDecision.teaRank)
        let baseline = VillageForecast.Result(label: label!, visit: visit, futures: 0)
        let width = menu.alternatives(visit: visit).count
        precondition(width > 1)
        let limit = 128 * width + width - 1
        let counter = ForecastProgress()
        let task = Task.detached {
            await VillageForecast.search(menu, in: town, streets: streets, original: baseline,
                                         deadline: .infinity, limit: limit, progress: counter)
        }
        let early = try await intermediate(counter, width: width, maximum: limit)
        let result = await task.value
        precondition(result?.futures == width * 128 && result?.futures == counter.completed)
        precondition(early < counter.completed)
        let unobserved = await VillageForecast.search(menu, in: town, streets: streets,
                                                     original: baseline, deadline: .infinity, limit: limit)
        precondition(unobserved == result)
        print("Appointment, paths per round", width, "observed", early, "final", counter.completed)

        let request = LocalDeliberation(town, planning: true)!
        let cancelled = ForecastProgress()
        let search = Task.detached {
            await request.evaluate(snapshot: town, streets: streets, deadline: .infinity,
                                   judge: { VillageDecision.teaRank($0) }, progress: cancelled)
        }
        let running = try await intermediate(cancelled, width: width, maximum: VillageForecast.maximum)
        search.cancel()
        let dismissed = await search.value
        let drained = cancelled.completed
        precondition(dismissed == nil && drained >= running && drained.isMultiple(of: width))
        precondition(drained < VillageForecast.maximum && counter.completed == result?.futures)
        print("Cancelled after", running, "completed paths, drained at", drained)
    }

    private static func overnight(_ town: VillageState) async throws {
        let request = OutlookRequest(town)!
        let expired = ForecastProgress()
        let decision = await LocalDeliberation.overnight(request).evaluate(
            snapshot: town, streets: streets, deadline: 0, judge: { _ in nil }, progress: expired)
        precondition(decision == nil && expired.completed == 0)
        let counter = ForecastProgress()
        let task = Task.detached {
            await request.search(in: town, streets: streets, deadline: .infinity, limit: 1024, progress: counter)
        }
        let early = try await intermediate(counter, width: 1, maximum: 1024)
        let result = await task.value
        precondition(result?.futures == 1024 && counter.completed == 1024 && early < counter.completed)
        print("Overnight paths", early, "final", counter.completed, "residents", request.contacts.count)
    }

    private static func intermediate(_ counter: ForecastProgress, width: Int, maximum: Int) async throws -> Int {
        let deadline = ProcessInfo.processInfo.systemUptime + 10
        var previous = 0
        while ProcessInfo.processInfo.systemUptime < deadline {
            let value = counter.completed
            precondition(value >= previous && value.isMultiple(of: width) && value < maximum)
            if previous > 0 && value > previous { return value }
            previous = value
            try await Task.sleep(nanoseconds: 500_000)
        }
        preconditionFailure("No intermediate search progress")
    }

    private static func incompleteRounds() async {
        let counter = ForecastProgress()
        let scores: [Int] = await ForecastBatch.collect(count: 33, deadline: .infinity,
                                                      progress: counter, pathsPerRound: 7) { index in
            index.isMultiple(of: 3) ? nil : index
        }
        precondition(scores == (0..<33).filter { !$0.isMultiple(of: 3) })
        precondition(counter.completed == scores.count * 7)
    }
}
