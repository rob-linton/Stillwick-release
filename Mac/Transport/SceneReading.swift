import Foundation

/// Aggregate progress only. No private resident state leaves the worker
/// in a timing packet. Reserve 0 and 1 for off and waiting.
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
              futures == 0 || microseconds != nil,
              (0...Self.maxFutures).contains(liveFutures), searching || liveFutures == 0,
              enabled || (!searching && gpu == nil && language == nil && cognition == nil) else { return nil }
        var token = String(signal)
        if busyMicroseconds > 0 { token += ".\(busyMicroseconds)" }
        if futures > 0 { token += ".f\(futures)" }
        if searching { token += ".s\(liveFutures)" }
        if let gpu {
            guard (1...1_000_000).contains(gpu.microseconds), (0...100).contains(gpu.goalPercent),
                  (1...30).contains(gpu.batch),
                  (0...1_000_000_000_000 / NeighbourShift.midpoint).contains(gpu.revision) else { return nil }
            token += ".g\(gpu.microseconds)_\(gpu.goalPercent)_\(gpu.batch)_\(gpu.revision)"
        }
        if let language {
            guard let packet = language.packet else { return nil }
            token += ".l" + packet
        }
        if let cognition {
            guard let packet = cognition.sceneToken else { return nil }
            token += ".c" + packet
        }
        return token
    }

    init?(performanceFields fields: ArraySlice<Substring>) {
        guard (1...7).contains(fields.count), let first = fields.first,
              let code = Int(first), (0...(Self.maxLatency + 2)).contains(code) else { return nil }
        self.init(enabled: code != 0, microseconds: code < 2 ? nil : code - 2)
        var remaining = fields.dropFirst()
        if let suffix = remaining.last, suffix.first == "c" {
            guard let sample = CognitionTelemetry.fromScene(suffix.dropFirst()) else { return nil }
            cognition = sample
            remaining = remaining.dropLast()
        }
        if let suffix = remaining.last, suffix.first == "l" {
            guard let sample = LanguageReading.read(suffix.dropFirst()) else { return nil }
            language = sample
            remaining = remaining.dropLast()
        }
        if let suffix = remaining.last, suffix.first == "g" {
            let values = suffix.dropFirst().split(separator: "_", omittingEmptySubsequences: false)
            guard values.count == 4, let us = Int(values[0]), let goal = Int(values[1]),
                  let batch = Int(values[2]), let revision = Int(values[3]) else { return nil }
            gpu = AIGPUReading(microseconds: us, goalPercent: goal, batch: batch, revision: revision)
            remaining = remaining.dropLast()
        }
        if let suffix = remaining.last, suffix.first == "s" {
            guard let count = Int(suffix.dropFirst()) else { return nil }
            searching = true
            liveFutures = count
            remaining = remaining.dropLast()
        }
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
