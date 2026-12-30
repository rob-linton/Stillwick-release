import SwiftUI

/// A private, directional model. To compare the other side of a
/// friendship, open that person's account without fabricating a mirror.
struct JournalMindBeliefs: View {
    let book: JournalBook
    let mind: ResidentMind
    let follow: (Int) -> Void

    var body: some View {
        let entries = mind.beliefs.sorted { ($0.day, $0.confidence, $0.other) > ($1.day, $1.confidence, $1.other) }
        VStack(alignment: .leading, spacing: 14) {
            Text("\(book.name(mind.person))’s view of others").font(JournalInk.title(25))
            if entries.isEmpty {
                JournalNote("No first-hand observations yet. Beliefs form through contact with other residents.")
            } else {
                JournalNote("Trust estimates future cooperation. Need estimates how much help a neighbour may need. Confidence measures how sure \(book.name(mind.person)) is. Scores run from 0 to 100.")
                ForEach(entries, id: \.other) { item in
                    JournalRule()
                    row(item)
                }
            }
        }
    }

    private func row(_ item: MindBelief) -> some View {
        let count = item.count == 1 ? "1 observation" : "\(item.count) observations"
        return VStack(alignment: .leading, spacing: 9) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                if book.state.minds.mind(item.other) != nil {
                    Button { follow(item.other) } label: {
                        HStack(spacing: 6) {
                            Text(book.name(item.other)).font(JournalInk.title(21))
                            Image(systemName: "arrow.up.right").font(.caption).accessibilityHidden(true)
                        }.foregroundStyle(JournalInk.pine)
                    }.buttonStyle(.plain).help("Open \(book.name(item.other))’s beliefs")
                } else {
                    Text(book.name(item.other)).font(JournalInk.title(21))
                }
                Spacer()
                JournalNote("\(count)  ·  \(JournalBook.date(item.day))")
            }
            HStack(spacing: 22) {
                score("Trust", item.trust)
                score("Need", item.need)
                score("Confidence", item.confidence)
            }
            JournalNote(surprise(item.error))
        }
    }

    private func score(_ label: String, _ value: Int) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(label).font(.system(size: 13)).foregroundStyle(JournalInk.faint)
            Text("\(value)").font(.system(size: 14, weight: .semibold)).monospacedDigit()
        }.accessibilityElement(children: .combine)
    }

    private func surprise(_ error: Int) -> String {
        guard error != 0 else { return "The latest cooperation score matched the prediction." }
        let amount = abs(error) == 1 ? "1 point" : "\(abs(error)) points"
        return "The latest cooperation score was \(amount) \(error < 0 ? "below" : "above") the prediction."
    }
}
