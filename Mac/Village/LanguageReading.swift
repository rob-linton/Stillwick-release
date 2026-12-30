import Foundation

/// MLX high-water mark in MiB. Timing excludes model load. No prompt,
/// response text, private facts or resident identifiers cross this channel.
struct LanguageReading: Codable, Equatable, Sendable {
    static let models = ["Qwen3 8B", "Qwen3 14B"]
    static let phases = ["loading", "thinking", "ready", "unavailable", "paused"]
    let model: String
    let phase: String
    var input = 0
    var output = 0
    var tenthsPerSecond = 0
    var milliseconds = 0
    var memoryMB = 0

    var packet: String? {
        guard let m = Self.models.firstIndex(of: model), let p = Self.phases.firstIndex(of: phase),
              (0...2048).contains(input), (0...96).contains(output),
              (0...9999).contains(tenthsPerSecond), (0...60000).contains(milliseconds),
              (0...99999).contains(memoryMB) else { return nil }
        return [m, p, input, output, tenthsPerSecond, milliseconds, memoryMB].map(String.init).joined(separator: "_")
    }

    static func read(_ packet: Substring) -> Self? {
        let v = packet.split(separator: "_").compactMap { Int($0) }
        guard v.count == 7, models.indices.contains(v[0]), phases.indices.contains(v[1]) else { return nil }
        let reading = Self(model: models[v[0]], phase: phases[v[1]], input: v[2], output: v[3],
                           tenthsPerSecond: v[4], milliseconds: v[5], memoryMB: v[6])
        return reading.packet == String(packet) ? reading : nil
    }
}
