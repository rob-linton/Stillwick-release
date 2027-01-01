import SwiftUI

/// These counters survive forgetting an individual encounter. Keep the
/// observed counts distinct from the model's smoothed expectations.
struct JournalMindPractice: View {
    let book: JournalBook
    let practice: PracticalMemory

    var body: some View {
        if !practice.crafts.isEmpty || !practice.sites.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                JournalLabel("Lessons from experience")
                ForEach(practice.crafts, id: \.key) { record in
                    line(AmbitionKind.allCases[record.key].topic, record, "plans fulfilled")
                }
                ForEach(practice.sites, id: \.key) { record in
                    if let place = book.state.places.sites.first(where: { $0.id == record.key }) {
                        line(place.kind.title, record, "visits with company")
                    }
                }
                JournalNote("These estimates draw on recent outcomes. A single attempt carries less weight than repeated experience.")
            }.padding(14).frame(maxWidth: .infinity, alignment: .leading)
                .background(JournalInk.margin, in: RoundedRectangle(cornerRadius: 10))
        }
    }

    private func line(_ title: String, _ record: PracticalMemory.Record, _ label: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(title).font(JournalInk.title(16))
            Spacer()
            Text("\(record.successes) of \(record.samples) \(label)")
            Text("Estimate \(Int((100 * record.estimate).rounded()))%").foregroundStyle(JournalInk.pine)
        }.font(.system(size: 13, weight: .medium)).monospacedDigit()
            .accessibilityElement(children: .combine)
    }
}
