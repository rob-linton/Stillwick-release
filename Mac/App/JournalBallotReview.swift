import SwiftUI

/// Compare only like horizons. Leave a missing observation blank, even
/// when a projection with the same number of days exists.
struct JournalBallotReview: View {
    let review: ForecastReview
    let showPolicy: (CouncilPolicy) -> Void
    @State private var checkpoint: Int?
    @State private var comparison = 0

    var body: some View {
        let paths = review.alternatives ?? []
        let index = checkpoint ?? max(0, review.readings.count - 1)
        let adopted = review.predictions[index]
        let actual = review.readings.indices.contains(index) ? review.readings[index] : nil
        let other = paths.indices.contains(comparison)
            ? paths[comparison].horizons?.first(where: { $0.days == adopted.days }) : nil
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                StudyHeading(symbol: "chart.xyaxis.line", heading: "Ballot  ·  " + JournalBook.watched(review.tick),
                             title: review.policy.title + (review.condition.map { " + " + $0.title } ?? ""),
                             detail: "\(review.readings.count) of \(review.predictions.count) checkpoints reached")
                Picker("Since ballot", selection: Binding(get: { index }, set: { checkpoint = $0 })) {
                    ForEach(Array(review.predictions.enumerated()), id: \.offset) { i, point in
                        Text("\(point.days) days").tag(i)
                    }
                }.pickerStyle(.segmented)
                if !paths.isEmpty {
                    Picker("Alternative", selection: $comparison) {
                        ForEach(Array(paths.enumerated()), id: \.offset) { i, path in
                            Text((path.policy?.title ?? "Ordinary queue") +
                                 (path.condition.map { " + " + $0.title } ?? "")).tag(i)
                        }
                    }
                }
                JournalComparison(adopted: adopted, other: other, actual: actual)
                let total = adopted.cases + paths.reduce(0) { $0 + $1.cases }
                JournalNote("\(total.formatted()) GPU stress cases across the retained forecasts. The village tests each path against the same conditions. Strain is the share under household pressure.")
                JournalNote("Observed results include later votes and events. A dash means the value is unavailable.")
                JournalCommunityLink(title: "Policy record") { showPolicy(review.policy) }
            }.padding(20).frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

private struct JournalComparison: View {
    let adopted: PolicyHorizon
    let other: PolicyHorizon?
    let actual: ForecastReview.Reading?

    var body: some View {
        Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 10) {
            GridRow {
                Text("Outcome").frame(maxWidth: .infinity, alignment: .leading)
                if other != nil { Text("Alternative") }
                Text("Adopted")
                Text("Observed").foregroundStyle(JournalInk.pine)
            }.font(.system(size: 13, weight: .semibold))
            Divider()
            row("Closed site-hours", hours(adopted.closed), other.map { hours($0.closed) }, actual.map { hours($0.closed) })
            row("Jobs finished", String(adopted.finished), other.map { String($0.finished) }, actual.map { String($0.jobs) })
            if adopted.community != nil {
                detail("Open projects", \.jobsWaiting)
                detail("Households short", \.shortfalls)
                detail("Wealth gap (coins)", \.gap)
                detail("Trust", \.trust)
                detail("Council confidence", \.confidence)
            }
            row("Strain", strain(adopted), other.map(strain), nil)
        }
        .font(.system(size: 14)).monospacedDigit().padding(14)
        .background(JournalInk.margin, in: RoundedRectangle(cornerRadius: 9))
    }

    private func detail(_ label: String, _ field: KeyPath<CommunityOutlook, Int>) -> some View {
        row(label, adopted.community.map { String($0[keyPath: field]) },
            other?.community.map { String($0[keyPath: field]) },
            actual?.community.map { String($0[keyPath: field]) })
    }

    private func row(_ label: String, _ estimate: String?, _ alternate: String?, _ observed: String?) -> some View {
        GridRow {
            Text(label)
            if other != nil { Text(alternate ?? "—").gridColumnAlignment(.trailing) }
            Text(estimate ?? "—").gridColumnAlignment(.trailing)
            Text(observed ?? "—").fontWeight(.semibold).foregroundStyle(JournalInk.pine)
                .gridColumnAlignment(.trailing)
        }
    }

    private func hours(_ count: Int) -> String { String(format: "%.1f", Double(count) / 2) }
    private func strain(_ p: PolicyHorizon) -> String {
        String(format: "%.1f%%", Double(p.strained) * 100 / Double(p.cases))
    }
}
