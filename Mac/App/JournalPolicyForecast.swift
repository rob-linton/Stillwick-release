import SwiftUI

/// The worker returns aggregate comparisons only. The first row uses the
/// rule that was active at the time, even after it has been replaced.
struct JournalPolicyForecast: View {
    let evidence: PolicyEvidence

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            JournalLabel("Three-day forecast", JournalInk.pine)
            Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 6) {
                GridRow {
                    Text("Rule")
                    Text("Closed hours")
                    Text("Jobs")
                    Text("Strain")
                }.font(.system(size: 12, weight: .medium)).foregroundStyle(JournalInk.faint)
                ForEach(Array(evidence.rows.enumerated()), id: \.offset) { index, row in
                    GridRow {
                        Text((row.policy?.title ?? "Ordinary queue") + (index == 0 ? "  ·  Current" : ""))
                            .fixedSize(horizontal: false, vertical: true)
                        Text(String(format: "%.1f", Double(row.closed) / 2))
                            .gridColumnAlignment(.trailing)
                        Text("\(row.finished)").gridColumnAlignment(.trailing)
                        Text(String(format: "%.1f%%", Double(row.strained) * 100 / 262144))
                            .gridColumnAlignment(.trailing)
                    }.font(.system(size: 13, weight: index == 0 ? .semibold : .regular)).monospacedDigit()
                        .accessibilityElement(children: .ignore).accessibilityLabel(row.caption)
                }
            }
            JournalNote("Strain is the share of 262,144 stress cases per rule with household pressure. Closed hours add up across sites. These projections can differ from the eventual outcome.")
        }.padding(12).frame(maxWidth: .infinity, alignment: .leading)
            .background(JournalInk.paper, in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(JournalInk.edge))
    }
}
