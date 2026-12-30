import SwiftUI

struct JournalCompany: View {
    let book: JournalBook
    let person: Villager
    let follow: (Int) -> Void
    let inspect: (Int) -> Void

    var body: some View {
        let ties = book.closest(to: person.id)
        if !ties.isEmpty {
            JournalLabel("Closest ties")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 142), alignment: .leading)], spacing: 12) {
                ForEach(ties.prefix(3), id: \.id) { tie in
                    Button { follow(tie.id) } label: {
                        VStack(alignment: .leading, spacing: 3) {
                            HStack {
                                Text(book.name(tie.id)).font(JournalInk.title(20))
                                Image(systemName: "arrow.up.right").font(.system(size: 10))
                            }.foregroundStyle(JournalInk.pine)
                            Text(tie.dates == 1 ? "Met on one day" : "Met on \(tie.dates) days")
                                .font(.system(size: 12)).foregroundStyle(JournalInk.faint)
                        }.contentShape(Rectangle())
                    }.buttonStyle(.plain)
                }
            }
            JournalNote("Ordered by \(person.name)’s affection. Each day together counts once.")
            JournalRule()
        }
        let memories = book.memories(of: person.id)
        if !memories.isEmpty {
            JournalLabel("Market memories")
            VStack(alignment: .leading, spacing: 10) {
                ForEach(memories, id: \.mark) { memory in
                    HStack(alignment: .firstTextBaseline, spacing: 15) {
                        Text("Market day \(memory.day)").font(.system(size: 12, weight: .medium))
                            .foregroundStyle(JournalInk.pine)
                        Text(book.account(memory)).font(JournalInk.prose(15))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            JournalRule()
        }
        JournalLabel("Recent encounters")
        JournalEvents(book: book, rows: book.visits(of: person.id).map(JournalEntry.encounter),
                      follow: follow, inspect: inspect)
    }
}
