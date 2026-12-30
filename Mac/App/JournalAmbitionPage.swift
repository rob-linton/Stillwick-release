import SwiftUI

struct JournalAmbitionPage: View {
    let book: JournalBook
    let goal: Ambition
    let bundle: Bundle
    let follow: (JournalDestination) -> Void

    var body: some View {
        HStack {
            JournalLabel("Plan \(goal.id)   ·   \(JournalBook.date(goal.day))")
            Spacer()
            JournalJump("Read the story", .story(goal.id), follow)
        }
        HStack(spacing: 20) {
            if let owner = book.people[goal.owner] {
                let present = book.state.lineage.person(owner.id) != nil
                JournalPortrait(person: owner, day: present ? book.state.lineage.day : nil, bundle: bundle)
                    .id(owner.id)
            }
            VStack(alignment: .leading, spacing: 9) {
                Text(goal.kind.topic).font(JournalInk.title(28))
                Text(book.wish(goal)).font(JournalInk.prose(17)).fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 14) {
                    JournalPersonLink(book: book, person: goal.owner, follow: follow)
                    JournalPersonLink(book: book, person: goal.partner, follow: follow)
                }
            }
        }
        HStack(spacing: 20) {
            Label(goal.status.label, systemImage: goal.status.active ? "flag" : "flag.checkered")
            Label(goal.settlement, systemImage: "wallet.pass")
            Label("\(goal.attempts) \(goal.attempts == 1 ? "delay" : "delays")", systemImage: "hourglass")
        }.font(.system(size: 14, weight: .medium)).foregroundStyle(JournalInk.pine)
            .padding(14).frame(maxWidth: .infinity, alignment: .leading)
            .background(JournalInk.margin, in: RoundedRectangle(cornerRadius: 8))
        if let last = JournalMoment.group(book.records(for: goal.id)).last, last.emblem != .chose {
            JournalLabel("Last entry")
            Text(last.text(in: book, for: goal)).font(JournalInk.prose(16))
            JournalNote(last.dateline)
        }
        let mail = book.correspondence(for: goal.id)
        if !mail.isEmpty {
            JournalLabel("Correspondence")
            ForEach(mail, id: \.id) { letter in
                JournalJump("\(letter.mailKind) \(letter.id)  ·  \(book.name(letter.sender)) to \(book.name(letter.recipient))  ·  \(letter.mailStatus)", .letter(letter.id), follow)
            }
        }
        JournalRule()
        JournalLabel("How the plan was chosen")
        Text(goal.choiceSource).font(JournalInk.title(21))
        if goal.learned {
            JournalNote("The local model compared plans using personal traits, ties, needs and past events. The record cannot tell which input mattered most.")
        } else {
            JournalNote("The village used its ordinary rules to select a plan. These rules also keep plans moving if the model is unavailable.")
        }
        if goal.attempts > 0 {
            JournalNote("Delays count the times a plan carried over while waiting for post, a neighbour or enough savings. The record does not identify each cause.")
        }
    }
}
