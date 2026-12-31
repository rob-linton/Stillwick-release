import Foundation

/// GPU time for one completed Metal batch and the cumulative estimate
/// for this half hour. Never a system-wide GPU utilisation percentage.
struct AIGPUReading: Equatable, Sendable {
    let microseconds: Int
    let goalPercent: Int
    let batch: Int
    let revision: Int
}

/// One display value for both processes. Zero denotes a measured interval
/// shorter than one microsecond. No sample yet is a distinct state.
struct AIReading: Equatable, Sendable {
    static let maxFutures = 8192
    let enabled: Bool
    let microseconds: Int?
    var busyMicroseconds = 0
    var futures = 0
    var gpu: AIGPUReading? = nil
    var language: LanguageReading? = nil
    var cognition: CognitionTelemetry? = nil
    var searching = false
    var liveFutures = 0

    var futureCountText: String? {
        guard enabled, microseconds != nil, futures > 0 else { return nil }
        return futures == 1 ? "1 future" : "\(futures) futures"
    }

    var busyText: String {
        switch busyMicroseconds {
        case 0..<1_000: return "\(busyMicroseconds) µs"
        case 1_000..<1_000_000: return String(format: "%.2f ms", Double(busyMicroseconds) / 1_000)
        default: return String(format: "%.2f s", Double(busyMicroseconds) / 1_000_000)
        }
    }

    var lastText: String? {
        guard enabled, let microseconds else { return nil }
        switch microseconds {
        case 0: return "<1 µs"
        case 1..<1000: return "\(microseconds) µs"
        case 1_000..<1_000_000: return String(format: "%.2f ms", Double(microseconds) / 1_000)
        default: return String(format: "%.2f s", Double(microseconds) / 1_000_000)
        }
    }
}

/// Session-only measurements of the worker's ranking and planning. Keep constant
/// space and retain no decisions, candidate data or wall-clock timestamps.
struct AIPerformance: Equatable, Sendable {
    static let limit: TimeInterval = 9
    private(set) var reading: AIReading
    private(set) var count = 0
    private var total: TimeInterval = 0

    init(enabled: Bool = true) {
        reading = AIReading(enabled: enabled, microseconds: nil)
    }

    var enabled: Bool { reading.enabled }
    var lastText: String? { reading.lastText }
    var meanText: String? { count == 0 ? nil : Self.measurement(total / Double(count)).lastText }

    func snapshot(busyMicroseconds: Int, searching: Bool = false, liveFutures: Int = 0,
                  gpu: AIGPUReading? = nil, language: LanguageReading? = nil,
                  cognition: CognitionTelemetry? = nil) -> Self {
        var copy = self
        copy.reading.busyMicroseconds = busyMicroseconds
        copy.reading.searching = searching
        copy.reading.liveFutures = liveFutures
        copy.reading.gpu = gpu
        copy.reading.language = language
        copy.reading.cognition = cognition
        return copy
    }

    mutating func record(seconds: TimeInterval, futures: Int = 0) {
        guard enabled, (0...Self.limit).contains(seconds), (0...AIReading.maxFutures).contains(futures) else { return }
        reading = Self.measurement(seconds)
        reading.futures = futures
        total += seconds
        count += 1
    }

    private static func measurement(_ seconds: TimeInterval) -> AIReading {
        let us = seconds * 1_000_000
        return AIReading(enabled: true, microseconds: us < 1 ? 0 : Int(us.rounded()))
    }
}
