import SwiftUI

/// Read only the owner's latest sample. Holding the page leaves this
/// strip live without resubscribing, scrolling or starting inference.
struct JournalLanguage: View {
    @Binding var reading: AIPerformance?
    var snapshot = false

    var body: some View {
        if let reading, reading.enabled, let sample = reading.reading.language {
            let active = sample.phase == "thinking"
            let period = active ? (snapshot ? "Sample" : "Live") : "Last"
            let hasRequest = sample.input > 0
            HStack(spacing: 9) {
                HStack(spacing: 11) {
                    Image(systemName: "brain").font(.system(size: 22))
                        .foregroundStyle(JournalInk.pine).accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 3) {
                        JournalLabel("LLM  ·  " + sample.phase, active ? JournalInk.pine : JournalInk.lacquer)
                        Text(sample.model).font(JournalInk.title(19))
                    }
                }.frame(width: 180, alignment: .leading)
                    .accessibilityElement(children: .combine)
                Rectangle().fill(JournalInk.edge).frame(width: 1, height: 31).accessibilityHidden(true)
                metric("\(period) speed", sample.tenthsPerSecond > 0
                       ? String(format: "%.1f tok/s", Double(sample.tenthsPerSecond) / 10) : nil)
                metric("\(period) prompt", hasRequest ? tokens(sample.input) : nil)
                metric("\(period) output", hasRequest ? tokens(sample.output) : nil)
                metric(active ? "Elapsed" : "Last inference", hasRequest ? duration(sample.milliseconds) : nil)
                if let memory = sample.activeMB {
                    metric("MLX active", "\(memory) MiB")
                }
                metric("MLX peak", sample.memoryMB > 0 || sample.activeMB != nil ? "\(sample.memoryMB) MiB" : nil)
            }
            .lineLimit(1).minimumScaleFactor(0.8)
            .padding(.horizontal, 32).padding(.vertical, 10)
            .background(JournalInk.margin)
            .help("Speed measures output tokens per second. Inference time excludes model loading. MLX reports its active memory at the latest sample and its peak since the worker started. A dash means no measurement is available.")
            if let context = reading.reading.cognition {
                activity(CognitionDisplay(context, live: active), context: context, live: active)
                if let cases = context.comparisons {
                    policy(cases, gpu: snapshot ? nil : reading.reading.gpu)
                }
            }
            JournalRule()
        }
    }

    private func policy(_ cases: Int, gpu: AIGPUReading?) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "chart.bar.xaxis").foregroundStyle(JournalInk.pine).accessibilityHidden(true)
            Text("Latest policy forecast  ·  \(cases.formatted()) GPU stress cases")
            Spacer(minLength: 0)
            if let gpu {
                Text("Personal goals  ·  Metal batch " + String(format: "%.3f ms", Double(gpu.microseconds) / 1000))
            }
        }
        .font(.system(size: 13, weight: .medium)).monospacedDigit()
        .foregroundStyle(JournalInk.pine).lineLimit(1).minimumScaleFactor(0.85)
        .padding(.horizontal, 32).padding(.bottom, 10).background(JournalInk.margin)
        .accessibilityElement(children: .combine)
        .help("Policy cases count the last completed comparison. The Metal batch measures a separate forecast for personal goals. Neither measures system-wide GPU utilisation.")
    }

    private func activity(_ summary: CognitionDisplay, context: CognitionTelemetry, live: Bool) -> some View {
        HStack(spacing: 16) {
            let label = context.research?.phase ?? context.task?.displayName
            Text(label.map { $0 + (live ? "  ·  " + summary.focus : "") } ?? summary.focus)
                .fontWeight(.semibold)
                .foregroundStyle(live ? JournalInk.pine : JournalInk.lacquer)
            Spacer(minLength: 0)
            if let run = context.research {
                let window = run.days > 0 ? "\(run.days) days  ·  " : ""
                Text(window + (run.records == 1 ? "1 review" : "\(run.records) reviews"))
            }
            Text(summary.count)
            Text(summary.activity).fontWeight(.semibold).foregroundStyle(JournalInk.pine)
        }
        .font(.system(size: 13, weight: .medium)).monospacedDigit()
        .lineLimit(1).minimumScaleFactor(0.85)
        .padding(.horizontal, 32).padding(.bottom, 11)
        .background(JournalInk.margin)
        .accessibilityElement(children: .combine)
        .help("Runs count completed requests in this session during the current village day. The active percentage measures time spent running the language model over the past 60 seconds. GPU batch time measures a separate forecast.")
    }

    private func tokens(_ count: Int) -> String {
        count == 1 ? "1 token" : "\(count) tokens"
    }

    private func duration(_ milliseconds: Int) -> String {
        milliseconds < 10 ? "<0.01 s" : String(format: "%.2f s", Double(milliseconds) / 1000)
    }

    private func metric(_ title: String, _ value: String?) -> some View {
        VStack(spacing: 4) {
            Text(title).font(.system(size: 12, weight: .medium)).foregroundStyle(JournalInk.faint)
            Text(value ?? "—").font(.system(size: 15, weight: .semibold))
                .monospacedDigit().foregroundStyle(JournalInk.pine)
        }.frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
    }
}
