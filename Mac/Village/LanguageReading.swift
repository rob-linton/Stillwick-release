import Foundation

/// MLX active and peak allocations in MiB. Timing excludes model load.
/// No prompts, responses or resident identifiers cross this channel.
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
    var activeMB: Int? = nil

    var packet: String? {
        guard let m = Self.models.firstIndex(of: model), let p = Self.phases.firstIndex(of: phase),
              (0...2048).contains(input), (0...128).contains(output),
              (0...9999).contains(tenthsPerSecond), (0...60000).contains(milliseconds),
              (0...99999).contains(memoryMB) else { return nil }
        // An older worker reports only peak. A missing eighth field must
        // remain distinguishable from a measured zero.
        var fields = [m, p, input, output, tenthsPerSecond, milliseconds, memoryMB]
        if let activeMB {
            guard (0...memoryMB).contains(activeMB) else { return nil }
            fields.append(activeMB)
        }
        return fields.map(String.init).joined(separator: "_")
    }

    static func read(_ packet: Substring) -> Self? {
        let v = packet.split(separator: "_").compactMap { Int($0) }
        guard (7...8).contains(v.count), models.indices.contains(v[0]), phases.indices.contains(v[1]) else { return nil }
        let reading = Self(model: models[v[0]], phase: phases[v[1]], input: v[2], output: v[3],
                           tenthsPerSecond: v[4], milliseconds: v[5], memoryMB: v[6],
                           activeMB: v.count == 8 ? v[7] : nil)
        return reading.packet == String(packet) ? reading : nil
    }
}
