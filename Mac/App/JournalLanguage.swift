import SwiftUI

/// Read only the owner's latest sample. Holding the page leaves this
/// strip live without resubscribing, scrolling or starting inference.
struct JournalLanguage: View {
    @Binding var reading: AIPerformance?

    var body: some View {
        if let reading, reading.enabled, let sample = reading.reading.language {
            let active = sample.phase == "thinking"
            let period = active ? "Live" : "Last"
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
            JournalRule()
        }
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
