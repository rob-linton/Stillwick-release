import Foundation

extension OutlookRequest {
    /// Forecast all contacts in one pass over each hypothetical day. Each
    /// path has its own later decisions. Every person gets the same sample
    /// count and the projection receives only the final threshold decisions.
    func search(in initial: VillageState, streets: District, deadline: TimeInterval,
                limit: Int = VillageForecast.maximum, progress: ForecastProgress? = nil) async -> VillageForecast.Result? {
        let clock = ProcessInfo.processInfo
        let count = min(VillageForecast.maximum, max(0, limit))
        let results: [Int] = await ForecastBatch.collect(count: count, deadline: deadline, progress: progress) { scenario in
            var world = initial
            let stop = revision + 46
            while world.neighbourhood.revision < stop {
                guard !Task.isCancelled, clock.systemUptime < deadline else { return nil }
                let next = (world.neighbourhood.revision + 1) * NeighbourShift.midpoint
                world.advance(next - world.elapsed, streets: streets, projecting: true)
                if !world.neighbourhood.revision.isMultiple(of: 2), world.neighbourhood.revision < stop {
                    VillageDecision.forecast(&world, scenario: scenario)
                }
            }
            var hits = 0
            for (i, contact) in contacts.enumerated() where contact.met(in: world.lineage) { hits |= 1 << i }
            return hits
        }
        guard !Task.isCancelled, !results.isEmpty else { return nil }
        var mask = 0
        for (i, contact) in contacts.enumerated() {
            let hits = results.reduce(0) { $0 + (($1 >> i) & 1) }
            let bias = initial.outlook.history.first { $0.person == contact.person }?.bias ?? 0
            if 100 * hits >= (50 - bias) * results.count { mask |= 1 << i }
        }
        return .init(label: mask, visit: nil, futures: results.count)
    }
}
