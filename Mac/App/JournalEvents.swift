import SwiftUI

struct JournalEvents: View {
    let book: JournalBook
    let events: [LifeEvent]
    let follow: (Int) -> Void

    var body: some View {
        if events.isEmpty {
            JournalNote(book.complete ? "No milestones have been recorded here yet." : "No matching entries in the recent record.")
        }
        LazyVStack(alignment: .leading, spacing: 14) {
            ForEach(events, id: \.id) { event in
                HStack(alignment: .top, spacing: 13) {
                    Image(systemName: event.kind.seal)
                        .font(.system(size: 16)).foregroundStyle(JournalInk.lacquer)
                        .frame(width: 35, height: 35).background(JournalInk.margin, in: Circle())
                    VStack(alignment: .leading, spacing: 6) {
                        Text(JournalBook.date(event.day))
                            .font(.system(size: 12, weight: .semibold)).foregroundStyle(JournalInk.faint)
                        Text(book.story(event)).font(JournalInk.prose(16))
                            .fixedSize(horizontal: false, vertical: true)
                        HStack(spacing: 16) {
                            link(event.subject)
                            if let second = event.other { link(second) }
                            if !event.witnesses.isEmpty {
                                Menu("More names") {
                                    ForEach(event.witnesses, id: \.self) { person in
                                        Button(book.name(person)) { follow(person) }.disabled(book.people[person] == nil)
                                    }
                                }.menuStyle(.borderlessButton).fixedSize()
                            }
                        }.foregroundStyle(JournalInk.pine).font(.system(size: 12, weight: .semibold))
                    }
                }
                JournalRule().padding(.leading, 48)
            }
        }
    }

    @ViewBuilder private func link(_ id: Int) -> some View {
        if let person = book.people[id] {
            Button { follow(id) } label: {
                HStack(spacing: 4) {
                    Text(person.name)
                    Image(systemName: "arrow.up.right").font(.system(size: 10))
                }
            }.buttonStyle(.plain).help("Follow \(person.name) in the family album")
        }
    }
}
