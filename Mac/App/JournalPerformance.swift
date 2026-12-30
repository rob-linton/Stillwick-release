import SwiftUI

/// Only the header reads this binding. A timing update leaves the list
/// and its scroll position alone, even while the reader holds the page.
struct JournalPerformance: View {
    @Binding var reading: AIPerformance?

    var body: some View {
        if let reading {
            HStack(spacing: 10) {
                Rectangle().fill(JournalInk.gold).frame(width: 1, height: 17)
                    .accessibilityHidden(true)
                JournalLabel("Local AI", JournalInk.pine)
                Text(status(reading))
                    .font(.system(size: 13, weight: .medium)).monospacedDigit()
                    .foregroundStyle(JournalInk.faint)
            }
            .accessibilityElement(children: .combine)
            .accessibilityHint(detail(reading))
            .help(detail(reading))
        }
    }

    private func status(_ sample: AIPerformance) -> String {
        guard sample.enabled else { return "Off" }
        guard let last = sample.lastText else { return "Awaiting first decision" }
        return "Last decision \(last)"
    }

    private func detail(_ sample: AIPerformance) -> String {
        guard sample.enabled else { return "The village is using its ordinary rules." }
        guard let mean = sample.meanText else {
            return "The first timing appears when the village accepts a decision. Local AI waits for two minutes without input and runs only on external power."
        }
        let timing = "Time spent ranking options on this Mac for the last accepted decision."
        guard sample.count > 1 else { return timing + " One decision this session." }
        return timing + " This session averaged \(mean) across \(sample.count) decisions."
    }
}
