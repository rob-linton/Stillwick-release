import SwiftUI

/// Read only the owner's latest sample. Holding the page leaves this
/// strip live without resubscribing, scrolling or starting inference.
struct JournalLanguage: View {
    @Binding var reading: AIPerformance?

    var body: some View {
        if let reading, reading.enabled, let sample = reading.reading.language {
            let active = sample.phase == "thinking"
            HStack(spacing: 12) {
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
                metric(active ? "Speed" : "Last speed", sample.tenthsPerSecond,
                       String(format: "%.1f tok/s", Double(sample.tenthsPerSecond) / 10))
                metric("Prompt tokens", sample.input, String(sample.input))
                metric("Output tokens", sample.output, String(sample.output))
                metric("Inference", sample.milliseconds,
                       String(format: "%.2f s", Double(sample.milliseconds) / 1000))
                metric("Peak MLX", sample.memoryMB, "\(sample.memoryMB) MiB")
            }
            .lineLimit(1).minimumScaleFactor(0.8)
            .padding(.horizontal, 32).padding(.vertical, 10)
            .background(JournalInk.margin)
            .help("Speed measures output tokens per second. Inference time excludes model loading. Peak MLX measures memory allocated by MLX. A dash means no measurement is available.")
            JournalRule()
        }
    }

    private func metric(_ title: String, _ count: Int, _ value: String) -> some View {
        VStack(spacing: 4) {
            Text(title).font(.system(size: 12, weight: .medium)).foregroundStyle(JournalInk.faint)
            Text(count > 0 ? value : "—").font(.system(size: 15, weight: .semibold))
                .monospacedDigit().foregroundStyle(JournalInk.pine)
        }.frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
    }
}
