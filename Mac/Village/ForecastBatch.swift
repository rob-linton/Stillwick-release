import Foundation

/// Shared utility task group. The caller admits one job across all displays.
/// A child consumes one complete, comparable unit. Don't queue a backlog.
enum ForecastBatch {
    static func width(processors: Int) -> Int { min(8, max(1, processors - 2)) }

    static func collect<T: Sendable>(count: Int, deadline: TimeInterval,
                                     progress: ForecastProgress? = nil, pathsPerRound: Int = 1,
                                     evaluate: @escaping @Sendable (Int) -> T?) async -> [T] {
        guard count > 0 else { return [] }
        let clock = ProcessInfo.processInfo
        let width = width(processors: clock.activeProcessorCount)
        return await withTaskGroup(of: (Int, T?).self) { group in
            var results = [T?](repeating: nil, count: count)
            var completed = 0
            func collectRound(_ index: Int, _ value: T?) {
                // An interrupted round has no comparable score. Publish
                // only paths that will participate in the final result.
                guard let value else { return }
                results[index] = value
                completed += pathsPerRound
                progress?.publish(completed)
            }
            for index in 0..<count {
                if index >= width, let (finished, scores) = await group.next() {
                    collectRound(finished, scores)
                }
                guard !Task.isCancelled, clock.systemUptime < deadline else { break }
                group.addTask { (index, evaluate(index)) }
            }
            for await (index, scores) in group { collectRound(index, scores) }
            // Add in scenario order, independent of completion order.
            return results.compactMap { $0 }
        }
    }
}
