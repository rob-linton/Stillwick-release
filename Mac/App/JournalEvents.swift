import SwiftUI

private extension StoryKind {
    var seal: String {
        switch self {
        case .walk: return "figure.walk"
        case .wave: return "hand.wave"
        case .tea: return "cup.and.saucer"
        case .comfort: return "heart"
        case .escort: return "figure.and.child.holdinghands"
        case .flowers: return "camera.macro"
        case .share: return "basket"
        case .repay: return "gift"
        case .picnic: return "leaf"
        case .lanterns: return "sparkles"
        case .feast: return "fork.knife"
        case .fireside: return "flame"
        case .traveller: return "suitcase"
        case .rivalry: return "person.2"
        }
    }
}

/// The same event always leads to the same resident, even if the name
/// or the shop counter now belongs to somebody else.
struct JournalEvents: View {
    let book: JournalBook
    let rows: [JournalEntry]
    let follow: (Int) -> Void
    var inspect: ((Int) -> Void)?

    var body: some View {
        if rows.isEmpty {
            JournalNote(book.complete ? "There are no matching entries in this part of the journal."
                                      : "No matching entries in the recent record.")
        }
        LazyVStack(alignment: .leading, spacing: 14) {
            ForEach(rows) { row in
                switch row {
                case .milestone(let event):
                    entry(event.kind.seal, JournalBook.date(event.day), book.story(event),
                          [event.subject] + [event.other].compactMap { $0 } + event.witnesses)
                case .encounter(let event):
                    entry(event.kind.seal, event.dateline, book.story(event), event.cast, choice: event)
                }
                JournalRule().padding(.leading, 48)
            }
        }
    }

    private func entry(_ icon: String, _ dateline: String, _ text: String, _ cast: [Int],
                       choice: StoryEvent? = nil) -> some View {
        HStack(alignment: .top, spacing: 13) {
            Image(systemName: icon)
                .font(.system(size: 16)).foregroundStyle(choice == nil ? JournalInk.lacquer : JournalInk.pine)
                .frame(width: 35, height: 35).background(JournalInk.margin, in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 7) {
                HStack(alignment: .firstTextBaseline) {
                    Text(dateline).foregroundStyle(JournalInk.faint)
                    Spacer(minLength: 4)
                    if let choice, let inspect {
                        Button { inspect(choice.id) } label: {
                            HStack(spacing: 5) {
                                Label(choice.source, systemImage: choice.learned ? "cpu" : "book.closed")
                                Image(systemName: "chevron.right").font(.system(size: 10))
                            }.foregroundStyle(choice.learned ? JournalInk.lacquer : JournalInk.pine)
                        }.buttonStyle(.plain).help("Read the Field Notes for this encounter")
                    }
                }.font(.system(size: 12, weight: .semibold))
                Text(text).font(JournalInk.prose(16)).fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(2)
                HStack(spacing: 16) {
                    ForEach(cast.prefix(2), id: \.self) { link($0) }
                    if let choice, let first = book.earlierGift(choice), !cast.contains(first.cast[0]) {
                        link(first.cast[0])
                    }
                    if cast.count > 2 {
                        Menu("More names") {
                            ForEach(cast.dropFirst(2), id: \.self) { person in
                                Button(book.name(person)) { follow(person) }.disabled(book.people[person] == nil)
                            }
                        }.menuStyle(.borderlessButton).fixedSize()
                    }
                }.foregroundStyle(JournalInk.pine).font(.system(size: 12, weight: .semibold))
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
