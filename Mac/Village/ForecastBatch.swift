import Foundation

/// Shared utility task group. The caller admits one job across all displays.
/// A child consumes one complete, comparable unit. Don't queue a backlog.
enum ForecastBatch {
    static func width(processors: Int) -> Int { min(8, max(1, processors - 2)) }

    static func collect<T: Sendable>(count: Int, deadline: TimeInterval,
                                     evaluate: @escaping @Sendable (Int) -> T?) async -> [T] {
        guard count > 0 else { return [] }
        let clock = ProcessInfo.processInfo
        let width = width(processors: clock.activeProcessorCount)
        return await withTaskGroup(of: (Int, T?).self) { group in
            var results = [T?](repeating: nil, count: count)
            for index in 0..<count {
                if index >= width, let (finished, scores) = await group.next() {
                    results[finished] = scores
                }
                guard !Task.isCancelled, clock.systemUptime < deadline else { break }
                group.addTask { (index, evaluate(index)) }
            }
            for await (index, scores) in group { results[index] = scores }
            // Add in scenario order, independent of completion order.
            return results.compactMap { $0 }
        }
    }
}
