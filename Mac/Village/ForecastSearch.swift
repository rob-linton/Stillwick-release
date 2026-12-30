import Foundation

extension VillageForecast {
    static let budget: TimeInterval = 0.55
    static let maximum = 1_536

    /// Use a single owner and a bounded group of utility tasks. Refill
    /// one slot at a time, never queue the whole search. Each child owns
    /// its simulated world. Cancellation propagates to all running paths.
    static func search(_ menu: VillageDecision, in state: VillageState, streets: District, original: Result,
                       deadline: TimeInterval, limit: Int = maximum) async -> Result? {
        guard let plan = VillageForecast(menu, in: state, streets: streets, original: original, limit: limit)
        else { return original }
        let clock = ProcessInfo.processInfo
        let width = min(4, max(1, clock.activeProcessorCount / 2))
        return await withTaskGroup(of: (Int, [Double]?).self) { group in
            var results = [[Double]?](repeating: nil, count: plan.rounds)
            for index in 0..<plan.rounds {
                if index >= width, let (finished, scores) = await group.next() {
                    results[finished] = scores
                }
                guard !Task.isCancelled, clock.systemUptime < deadline else { break }
                group.addTask {
                    (index, plan.round(index) { clock.systemUptime < deadline })
                }
            }
            for await (index, scores) in group { results[index] = scores }
            // Restore scenario order before adding floating-point scores.
            return plan.resolve(results.compactMap { $0 })
        }
    }
}
