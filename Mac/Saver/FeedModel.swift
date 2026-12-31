import Foundation

/// The language session can finish while CPU search continues. Only the
/// model's own phase tells us whether a decode rate is still live.
struct FeedModel {
    let name: String
    let status: String
    let speed: String?
    let details: String
    let live: Bool

    init(_ reading: AIReading) {
        let sample = reading.language
        name = sample?.model ?? "Local planner"
        live = sample?.phase == "thinking"
        guard let sample, live || sample.phase == "ready" else {
            status = sample?.phase.uppercased() ?? "NO LLM"
            speed = nil
            details = "Planner time  ·  " + reading.busyText + " in the last minute"
            return
        }

        var fields: [String] = []
        if live || sample.input > 0 {
            status = live ? "LIVE" : "LAST RUN"
            speed = sample.output > 0 && sample.tenthsPerSecond > 0
                ? String(format: "%.1f tok/s", Double(sample.tenthsPerSecond) / 10)
                : nil
            fields.append("\(sample.input) in")
            fields.append("\(sample.output) out")
            fields.append(sample.milliseconds < 10 ? "<0.01 s" :
                          String(format: "%.2f s", Double(sample.milliseconds) / 1000))
        } else {
            status = "READY"
            speed = nil
            if reading.cognition == nil { fields.append("Waiting for a plan") }
            else if sample.activeMB == nil && sample.memoryMB == 0 { fields.append("Model loaded") }
        }
        if let active = sample.activeMB {
            fields.append("MLX \(active) MiB")
        } else if sample.memoryMB > 0 {
            fields.append("Peak \(sample.memoryMB) MiB")
        }
        details = fields.joined(separator: "  ·  ")
    }
}
