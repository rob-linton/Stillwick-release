import SwiftUI

struct JournalPostIndex: View {
    let book: JournalBook
    let tab: JournalTab
    let goals: [Ambition]
    let letters: [Letter]
    let selected: Int?
    let select: (Int) -> Void

    var body: some View {
        ScrollViewReader { reader in
            ScrollView {
                VStack(alignment: .leading, spacing: 4) {
                    switch tab {
                    case .post:
                        heading("Recent post")
                        ForEach(letters, id: \.id) { mail in
                            let icon = mail.cargo ? "shippingbox" : mail.replyTo == nil ? "envelope" : "arrowshape.turn.up.left"
                            row(mail.id, icon, "\(book.name(mail.sender)) → \(book.name(mail.recipient))",
                                "\(mail.mailKind) \(mail.id)  ·  \(mail.mailStatus)")
                        }
                    case .ambitions:
                        chapter("Underway", active: true)
                        chapter("Earlier plans", active: false)
                    default:
                        heading("Latest activity")
                        ForEach(goals, id: \.id) { goal in
                            row(goal.id, goal.kind.emblem, goal.kind.topic,
                                "\(book.name(goal.owner)) & \(book.name(goal.partner))")
                        }
                    }
                }.frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 14).padding(.bottom, 16).padding(.top, tab == .stories ? 0 : 12)
            }.onChange(of: selected, initial: true) {
                if let selected { reader.scrollTo(selected) }
            }
        }
    }

    @ViewBuilder private func chapter(_ title: String, active: Bool) -> some View {
        let list = goals.filter { $0.status.active == active }
        if !list.isEmpty {
            heading(title)
            ForEach(list, id: \.id) { goal in
                row(goal.id, goal.kind.emblem, book.name(goal.owner), goal.kind.topic)
            }
        }
    }

    private func heading(_ title: String) -> some View {
        JournalLabel(title).padding(.top, 10).padding(.bottom, 6).padding(.leading, 8)
    }

    private func row(_ id: Int, _ icon: String, _ label: String, _ detail: String) -> some View {
        let active = id == selected
        return Button { select(id) } label: {
            HStack(spacing: 10) {
                Image(systemName: icon).font(.system(size: 16, weight: .medium))
                    .frame(width: 21).foregroundStyle(active ? JournalInk.silk : JournalInk.lacquer)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(label).font(.system(size: 14, weight: .semibold))
                    Text(detail).font(.system(size: 12)).foregroundStyle(active ? JournalInk.silk : JournalInk.faint)
                }.fixedSize(horizontal: false, vertical: true)
            }.padding(.horizontal, 10).padding(.vertical, 9)
                .frame(maxWidth: .infinity, alignment: .leading)
                .foregroundStyle(active ? JournalInk.paper : JournalInk.indigo)
                .background(active ? JournalInk.indigo : .clear, in: RoundedRectangle(cornerRadius: 7))
                .contentShape(Rectangle())
        }.buttonStyle(.plain).id(id).accessibilityAddTraits(active ? .isSelected : [])
    }
}
