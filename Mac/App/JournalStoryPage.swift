import SwiftUI

struct JournalStoryPage: View {
    let book: JournalBook
    let goal: Ambition
    let follow: (JournalDestination) -> Void

    var body: some View {
        let record = book.records(for: goal.id)
        HStack {
            JournalLabel("Story \(goal.id)   ·   \(goal.status.label)")
            Spacer()
            JournalJump("Ambition", .ambition(goal.id), follow)
        }
        Text(goal.kind.topic).font(JournalInk.title(31))
        HStack(spacing: 11) {
            JournalPersonLink(book: book, person: goal.owner, follow: follow)
            Image(systemName: "link").font(.system(size: 12)).foregroundStyle(JournalInk.gold)
            JournalPersonLink(book: book, person: goal.partner, follow: follow)
            Spacer()
            Label(goal.choiceSource, systemImage: goal.learned ? "cpu" : "calendar")
                .font(.system(size: 13, weight: .medium)).foregroundStyle(JournalInk.faint)
                .help("How the village chose this ambition. The post follows village rules.")
        }
        JournalRule()
        if record.first?.step != .chose {
            Text(book.wish(goal)).font(JournalInk.prose(17)).fixedSize(horizontal: false, vertical: true)
            JournalNote("Planned on \(JournalBook.date(goal.day)). Some early entries have left the journal.")
            ForEach(book.correspondence(for: goal.id).filter { mail in !record.contains { $0.letter == mail.id } },
                    id: \.id) { mail in
                JournalJump("\(mail.mailKind) \(mail.id)  ·  \(JournalBook.date(mail.day))", .letter(mail.id), follow)
            }
        }
        JournalPostTimeline(book: book, goal: goal, entries: record, follow: follow)
    }
}

/// Each step is drawn once in its original order, including entries
/// which share one instant. A letter counts as delivered only at arrival.
struct JournalPostTimeline: View {
    let book: JournalBook
    let goal: Ambition
    let entries: [PostRecord]
    var follow: ((JournalDestination) -> Void)?

    var body: some View {
        let rows = JournalMoment.group(entries)
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(rows, id: \.tick) { row in
                HStack(alignment: .top, spacing: 14) {
                    emblem(row.emblem, last: row.tick == rows.last?.tick)
                    VStack(alignment: .leading, spacing: 5) {
                        Text(row.dateline)
                            .font(.system(size: 12, weight: .semibold)).foregroundStyle(JournalInk.faint)
                        Text(row.text(in: book, for: goal))
                            .font(JournalInk.prose(16)).fixedSize(horizontal: false, vertical: true)
                    }.padding(.bottom, 19).frame(maxWidth: .infinity, alignment: .leading)
                    if let follow, let id = row.firstMention,
                       let item = book.state.post.letters.first(where: { $0.id == id && $0.goal == goal.id }) {
                        JournalJump("\(item.mailKind) \(item.id)", .letter(item.id), follow)
                            .help("Follow this item in the Post Office").fixedSize()
                    }
                }
            }
        }
    }

    private func emblem(_ step: PostStep, last: Bool) -> some View {
        let stamp: String
        switch step {
        case .chose: stamp = goal.kind.emblem
        case .saved: stamp = "wallet.pass"
        case .wrote: stamp = "pencil"
        case .posted: stamp = "envelope"
        case .sorted: stamp = "tray.full"
        case .departed: stamp = "paperplane"
        case .delivered: stamp = "tray.and.arrow.down"
        case .read: stamp = "envelope.open"
        case .replied: stamp = "arrowshape.turn.up.left"
        case .visited: stamp = "person.2"
        case .finished: stamp = "checkmark"
        case .deferred: stamp = "hourglass"
        case .abandoned: stamp = "xmark"
        }
        return VStack(spacing: 0) {
            Image(systemName: stamp).font(.system(size: 14, weight: .semibold))
                .foregroundStyle(last ? JournalInk.silk : JournalInk.lacquer)
                .frame(width: 32, height: 32)
                .background(last ? JournalInk.indigo : JournalInk.margin, in: Circle())
                .overlay(Circle().strokeBorder(JournalInk.edge, lineWidth: 1))
            Rectangle().fill(last ? .clear : JournalInk.edge).frame(width: 1)
        }.accessibilityHidden(true)
    }
}
