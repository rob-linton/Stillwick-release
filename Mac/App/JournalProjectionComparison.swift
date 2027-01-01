import SwiftUI

/// The model compares paths from a vote. The target on the policy page
/// starts at the next full day after adoption. Keep the two clocks apart.
struct JournalProjectionComparison: View {
    let projection: CouncilProjection

    var body: some View {
        let complete = projection.samples == 144
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                JournalLabel("From the vote", JournalInk.pine)
                Spacer()
                JournalNote(JournalBook.watched(projection.tick))
            }
            Grid(alignment: .leading, horizontalSpacing: 15, verticalSpacing: 6) {
                GridRow {
                    Text("Three-day comparison")
                    Text("Hours")
                    Text("Site-hours closed")
                    Text("Jobs done")
                }.foregroundStyle(JournalInk.faint)
                line("Ordinary rules", halfHours: 144, closures: projection.current.closed,
                     finished: projection.current.finished)
                line("Proposed rule", halfHours: 144, closures: projection.proposed.closed,
                     finished: projection.proposed.finished)
                if projection.samples > 0 {
                    line(complete ? "Observed" : "Observed so far", halfHours: projection.samples,
                         closures: projection.closed, finished: projection.finished)
                        .fontWeight(.bold).foregroundStyle(JournalInk.pine)
                }
            }.font(.system(size: 13, weight: .medium)).monospacedDigit()
            if complete {
                let error = abs(projection.proposed.closed - projection.closed)
                JournalNote("Forecast error  ·  " + String(format: "%.1f site-hours closed", Double(error) / 2))
            }
            let length = projection.proposed.condition?.days == 2 ? "two" : "three"
            JournalNote("The forecast assumes an immediate start. Observations include any wait for a vote. The public target covers \(length) full days after adoption.")
            if projection.proposed.horizons != nil {
                JournalPolicyForecast(projection: projection)
            }
        }.padding(13).frame(maxWidth: .infinity, alignment: .leading)
            .background(JournalInk.margin, in: RoundedRectangle(cornerRadius: 8))
    }

    private func line(_ label: String, halfHours: Int, closures: Int, finished: Int) -> some View {
        GridRow {
            Text(label)
            Text(String(format: "%.1f", Double(halfHours) / 2)).gridColumnAlignment(.trailing)
            Text(String(format: "%.1f", Double(closures) / 2)).gridColumnAlignment(.trailing)
            Text("\(finished)").gridColumnAlignment(.trailing)
        }.accessibilityElement(children: .combine)
    }
}
