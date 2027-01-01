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
                JournalLabel(reading.reading.language == nil ? "Local AI" : "Planner", JournalInk.pine)
                Text(status(reading))
                    .font(.system(size: 13, weight: .medium)).monospacedDigit()
                    .lineLimit(1).minimumScaleFactor(0.85)
                    .foregroundStyle(JournalInk.faint)
            }
            .accessibilityElement(children: .combine)
            .accessibilityHint(detail(reading))
            .help(detail(reading))
        }
    }

    private func status(_ sample: AIPerformance) -> String {
        guard sample.enabled else { return "Off" }
        if sample.reading.searching {
            let count = sample.reading.liveFutures
            if count == 0 { return "Searching…" }
            return count == 1 ? "1 future so far" : "\(count) futures so far"
        }
        guard let last = sample.lastText else { return "Awaiting first decision" }
        if let count = sample.reading.futureCountText { return "\(count) · \(last)" }
        return "Last decision \(last)"
    }

    private func detail(_ sample: AIPerformance) -> String {
        guard sample.enabled else { return "The village is using its ordinary rules." }
        if sample.reading.searching { return "Simulated futures completed so far in the current search." }
        guard let mean = sample.meanText else {
            return "The first timing appears when the village accepts a decision. Local AI needs external power and spare capacity. It waits two seconds in the full saver and two minutes on the desktop."
        }
        let timing = sample.reading.futureCountText.map {
            "The local AI simulated \($0) for its last accepted decision. Elapsed time includes planning, ranking and any language model work during that decision."
        } ?? "Time spent ranking options on this Mac for the last accepted decision."
        guard sample.count > 1 else { return timing + " One decision this session." }
        return timing + " This session averaged \(mean) across \(sample.count) decisions."
    }
}
