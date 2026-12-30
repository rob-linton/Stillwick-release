import Foundation

/// The timing channel carries only rounded measurements and an optional
/// count of simulated futures. Reserve 0 and 1 for off and waiting.
extension AIReading {
    private static let maxLatency = Int(AIPerformance.limit * 1_000_000)
    private static let maxBusy = 60_000_000

    var signal: Int? {
        guard let microseconds else { return enabled ? 1 : 0 }
        guard enabled, (0...Self.maxLatency).contains(microseconds) else { return nil }
        return microseconds + 2
    }

    /// Preserve older packets byte for byte. The tagged suffix is independent
    /// of busy time, which can expire while the last decision stays visible.
    var performanceToken: String? {
        guard let signal, (0...Self.maxBusy).contains(busyMicroseconds),
              enabled || busyMicroseconds == 0, (0...Self.maxFutures).contains(futures),
              futures == 0 || microseconds != nil else { return nil }
        var token = String(signal)
        if busyMicroseconds > 0 { token += ".\(busyMicroseconds)" }
        if futures > 0 { token += ".f\(futures)" }
        return token
    }

    init?(performanceFields fields: ArraySlice<Substring>) {
        guard (1...3).contains(fields.count), let first = fields.first,
              let code = Int(first), (0...(Self.maxLatency + 2)).contains(code) else { return nil }
        self.init(enabled: code != 0, microseconds: code < 2 ? nil : code - 2)
        var remaining = fields.dropFirst()
        if let suffix = remaining.last, suffix.first == "f" {
            guard let count = Int(suffix.dropFirst()) else { return nil }
            futures = count
            remaining = remaining.dropLast()
        }
        if let field = remaining.first {
            guard remaining.count == 1, let busy = Int(field) else { return nil }
            busyMicroseconds = busy
        }
        // Reuse the writer's bounds and reject aliases such as .f01 or .0.
        guard performanceToken == fields.joined(separator: ".") else { return nil }
    }
}
