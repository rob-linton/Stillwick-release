import SwiftUI

struct JournalMindMemories: View {
    let book: JournalBook
    let mind: ResidentMind

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("What \(book.name(mind.person)) remembers").font(JournalInk.title(25))
            JournalMindPractice(book: book, practice: mind.practice)
            if mind.memories.isEmpty {
                JournalNote("No individual encounters retained at present.")
            } else {
                JournalNote("Most recent first. Strength measures how strongly an experience is retained. Confidence measures its certainty. Both range from 0 to 100.")
                ForEach(Array(mind.memories.reversed().enumerated()), id: \.offset) { entry in
                    JournalRule()
                    row(entry.element)
                }
            }
        }
    }

    private func row(_ memory: MindMemory) -> some View {
        let site = memory.site.flatMap { id in book.state.places.sites.first { $0.id == id } }
        let activity = site?.kind.title ?? memory.kind.title
        let detail = memory.other.map { "  ·  \(book.name($0))" } ?? ""
        let count = memory.count == 1 ? "Once" : "\(memory.count) times"
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(activity + detail).font(JournalInk.title(20))
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
                JournalNote(JournalBook.date(memory.day))
            }
            HStack(spacing: 20) {
                Label(count, systemImage: "arrow.triangle.2.circlepath").foregroundStyle(JournalInk.pine)
                Text("Strength  \(memory.strength)")
                Text("Confidence  \(memory.confidence)")
            }.font(.system(size: 13, weight: .medium)).monospacedDigit().accessibilityElement(children: .combine)
        }
    }
}
