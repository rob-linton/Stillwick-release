import SwiftUI

/// Keep each resident's response and evidence together. Two people can
/// share an encounter without drawing the same conclusion from it.
struct JournalMindReflections: View {
    let book: JournalBook
    let mind: ResidentMind

    var body: some View {
        let entries = book.state.reflections.reversed().filter {
            $0.actor == mind.person && $0.text(in: book.state.lineage) != nil
        }
        VStack(alignment: .leading, spacing: 16) {
            if entries.isEmpty {
                Text("Reflections by \(book.name(mind.person))").font(JournalInk.title(25))
                JournalNote("No recent reflections from the local language model for this resident.")
                if !book.state.reflections.isEmpty {
                    JournalNote("A brain beside a resident’s name marks a recorded reflection.")
                }
            } else {
                ForEach(entries, id: \.tick) { record in
                    if record.tick != entries.first?.tick { JournalRule() }
                    entry(record)
                }
                JournalNote("A reflection can shape later decisions. Each resident weighs a shared experience independently.")
            }
        }
    }

    private func entry(_ record: CognitionRecord) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if let text = record.text(in: book.state.lineage) {
                JournalMindChoice(heading: record.kind.title, model: record.model, tick: record.tick,
                                  text: text, aim: record.aim)
            }
            if let memory = record.evidence {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Image(systemName: "book").foregroundStyle(JournalInk.pine).accessibilityHidden(true)
                    Text(memory.kind.title).font(JournalInk.prose(15))
                    Spacer(minLength: 0)
                    JournalNote(JournalMindChoice.stamp(memory.tick))
                }
                .padding(.horizontal, 14).padding(.vertical, 11)
                .background(JournalInk.margin, in: RoundedRectangle(cornerRadius: 8))
            }
        }
    }
}
