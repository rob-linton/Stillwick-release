import AppKit

extension FeedChecks {
    /// Fixtures exercise the state labels. Gallery images use recorded packets.
    static func checkModel(_ reading: AIReading) {
        var planner = reading
        planner.busyMicroseconds = 2_700_000
        let fallback = FeedModel(planner)
        precondition(fallback.name == "Local planner" && fallback.status == "NO LLM")
        precondition(fallback.details.contains("2.70 s") && fallback.speed == nil)

        for model in LanguageReading.models {
            func header(_ phase: String, input: Int = 259, output: Int = 16,
                        active: Int? = 4538) -> FeedModel {
                planner.language = LanguageReading(model: model, phase: phase, input: input, output: output,
                                                   tenthsPerSecond: output > 0 ? 135 : 0, milliseconds: 1850,
                                                   memoryMB: 4937, activeMB: active)
                return FeedModel(planner)
            }
            let readingPrompt = header("thinking", output: 0)
            precondition(readingPrompt.live && readingPrompt.speed == nil)
            precondition(readingPrompt.details.contains("0 out") && readingPrompt.details.contains("1.85 s"))
            let generating = header("thinking")
            precondition(generating.name == model && generating.status == "LIVE" && generating.live)
            precondition(generating.speed == "13.5 tok/s")
            precondition(generating.details == "259 in  ·  16 out  ·  1.85 s  ·  MLX 4538 MiB")
            precondition(FeedGauge.cpuText(planner) == "Plan  8120 futures  ·  5.50 s")

            // A completed language draft can precede the end of CPU search.
            planner.searching = true
            let finished = header("ready")
            precondition(!finished.live && finished.status == "LAST RUN" && finished.speed == generating.speed)
            planner.searching = false
            let legacy = header("ready", active: nil)
            precondition(legacy.details.contains("Peak 4937 MiB") && !legacy.details.contains("MLX"))
            let ready = header("ready", input: 0, output: 0, active: 0)
            precondition(ready.status == "READY" && ready.speed == nil && ready.details.contains("MLX 0 MiB"))
            for phase in ["loading", "paused", "unavailable"] {
                let inactive = header(phase)
                precondition(!inactive.live && inactive.status == phase.uppercased())
                precondition(inactive.speed == nil && inactive.details == fallback.details)
            }
        }
    }
}
