import SwiftUI

/// The public ledger can survive its speakers and the detailed minutes.
/// A forecast error is meaningful only after a complete observation.
struct JournalPolicyArchive: View {
    let lessons: [PublicLesson]
    let forecasts: [ForecastReview]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !forecasts.isEmpty {
                JournalLabel("After the ballot", JournalInk.pine)
                ForEach(forecasts, id: \.tick) { item in
                    observation(item)
                    JournalRule()
                }
            }
            if !lessons.isEmpty {
                let passed = lessons.filter(\.success).count
                HStack(alignment: .firstTextBaseline) {
                    JournalLabel("Public record", JournalInk.pine)
                    Spacer()
                    JournalNote("\(passed) of \(lessons.count) met the target")
                }
            }
            ForEach(lessons, id: \.tick) { item in
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: item.success ? "checkmark.seal.fill" : "exclamationmark.circle")
                        .foregroundStyle(item.success ? JournalInk.pine : JournalInk.lacquer)
                        .accessibilityLabel(item.success ? "Target met" : "Target missed")
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Day \(VillageDate(ticks: item.tick).day)  ·  Sponsored by " + item.sponsor.name)
                            .font(.system(size: 14, weight: .semibold))
                        Text(item.outcome).font(JournalInk.prose(15)).fixedSize(horizontal: false, vertical: true)
                        if let error = item.error {
                            let distance = String(format: "%.1f", Double(error) / 2)
                            JournalNote("Forecast error  ·  \(distance) site-hours closed")
                        }
                    }
                }.accessibilityElement(children: .combine)
            }
        }.padding(14).frame(maxWidth: .infinity, alignment: .leading)
            .background(JournalInk.margin, in: RoundedRectangle(cornerRadius: 9))
    }

    private func observation(_ item: ForecastReview) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Text("Ballot  ·  " + JournalBook.watched(item.tick))
                .font(.system(size: 14, weight: .semibold)).monospacedDigit()
            if let report = item.report {
                Text(report).font(JournalInk.prose(15)).fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: 12) {
                ForEach(item.predictions, id: \.days) { path in
                    let measured = item.samples >= path.days * 48
                    Label("\(path.days) days", systemImage: measured ? "checkmark.circle.fill" : "clock")
                        .foregroundStyle(measured ? JournalInk.pine : JournalInk.faint)
                        .font(.system(size: 13, weight: .medium))
                        .accessibilityLabel("\(path.days) days, " + (measured ? "observed" : "pending"))
                }
            }
            if item.report == nil {
                JournalNote("The first comparison is due three watched days after the ballot.")
            }
        }
    }
}
