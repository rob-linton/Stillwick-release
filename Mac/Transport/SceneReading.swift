import Foundation

/// Only the rounded reading crosses the local channel. Reserve 0 and 1
/// for off and waiting, preserving a genuine sub-microsecond result.
extension AIReading {
    var signal: Int {
        guard enabled else { return 0 }
        return microseconds.map { $0 + 2 } ?? 1
    }

    init?(signal: Int) {
        guard (0...(Int(AIPerformance.limit * 1_000_000) + 2)).contains(signal) else { return nil }
        self.init(enabled: signal != 0, microseconds: signal < 2 ? nil : signal - 2)
    }
}
