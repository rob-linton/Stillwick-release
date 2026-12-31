import SwiftUI

/// Field Notes distinguishes a recorded social choice from the viewer's
/// current AI preference, and an observed link from a causal explanation.
struct JournalChoice: View {
    let book: JournalBook
    @Binding var selected: Int?

    var body: some View {
        let history = book.state.stories.history
        if let visit = history.first(where: { $0.id == selected }) ?? history.last {
            HStack {
                JournalLabel("Encounters")
                Spacer()
                Menu(visit.id == history.last?.id ? "Latest encounter" : "Encounter \(visit.id)") {
                    Button("Latest encounter") { selected = nil }
                    Divider()
                    ForEach(history.reversed(), id: \.id) { event in
                        Button("\(event.dateline)  ·  \(event.reason)") { selected = event.id }
                    }
                }.menuStyle(.borderlessButton).fixedSize()
            }
            Text(book.story(visit)).font(JournalInk.title(23)).fixedSize(horizontal: false, vertical: true)
            Text("\(visit.source)  ·  \(visit.dateline)")
                .font(.system(size: 13, weight: .semibold)).foregroundStyle(JournalInk.pine)
            let trail = book.giftTrail(endingAt: visit)
            if trail.count > 1 {
                JournalLabel("Follow the gifts", JournalInk.pine)
                Grid(alignment: .leading, horizontalSpacing: 18, verticalSpacing: 9) {
                    ForEach(trail, id: \.id) { gift in
                        GridRow(alignment: .firstTextBaseline) {
                            Text(JournalBook.date(gift.day)).font(.system(size: 12, weight: .medium))
                                .foregroundStyle(JournalInk.faint)
                            Text("\(book.name(gift.cast[0])) → \(book.name(gift.cast[1]))").font(JournalInk.prose(15))
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Text(gift.source).font(.system(size: 12, weight: .medium))
                                .foregroundStyle(gift.learned ? JournalInk.lacquer : JournalInk.pine)
                                .gridColumnAlignment(.trailing)
                        }
                    }
                }.padding(13).background(JournalInk.margin, in: RoundedRectangle(cornerRadius: 8))
            }
            if trail.first?.cause != nil {
                JournalNote("An earlier gift has dropped out of the recent record.")
            }
            if visit.sponsor != nil {
                JournalNote("The helper supplied food from home. Follow the request and each response in Society → Decisions while the arrangement is on record.")
            } else if visit.learned {
                JournalNote("The model ranked available choices. The journal cannot tell which input mattered most.")
            } else {
                JournalNote("The village followed its ordinary schedule. The recorded occasion was \(visit.reason).")
            }
            JournalRule()
        }
    }
}
