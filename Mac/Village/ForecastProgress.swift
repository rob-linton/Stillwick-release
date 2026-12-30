import Synchronization

/// One counter per search. Only the task collecting finished rounds writes
/// it. The existing presentation callbacks can sample it without waiting
/// for a worker. No other data is published through this counter.
final class ForecastProgress: Sendable {
    private let count = Atomic<Int>(0)

    var completed: Int { count.load(ordering: .relaxed) }

    func publish(_ paths: Int) {
        count.store(paths, ordering: .relaxed)
    }
}
