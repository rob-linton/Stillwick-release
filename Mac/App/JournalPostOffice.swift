import SwiftUI

/// This page shows the actual addressee and recorded route. It never
/// invents a letter's text or infers arrival from the flight's end time.
struct JournalPostOffice: View {
    let book: JournalBook
    let letter: Letter
    let panorama: CGImage?
    let follow: (JournalDestination) -> Void

    var body: some View {
        let goal = book.state.post.goals.first { $0.id == letter.goal }
        HStack {
            JournalLabel("\(letter.mailKind) \(letter.id)   ·   \(letter.mailStatus)")
            Spacer()
            if let goal { JournalJump(goal.kind.topic, .story(goal.id), follow) }
        }
        JournalEnvelope(book: book, letter: letter, panorama: panorama)
        HStack(spacing: 12) {
            JournalPersonLink(book: book, person: letter.sender, follow: follow)
            Image(systemName: "arrow.right").foregroundStyle(JournalInk.gold)
            JournalPersonLink(book: book, person: letter.recipient, follow: follow)
            Spacer()
            if let id = letter.carrier {
                Text("Carrier").font(.system(size: 12)).foregroundStyle(JournalInk.faint)
                JournalPersonLink(book: book, person: id, follow: follow)
            }
        }
        if !letter.route.isEmpty {
            HStack(spacing: 10) {
                Image(systemName: "paperplane").accessibilityHidden(true)
                Text(letter.route.map { $0.panel.rawValue }.joined(separator: "   →   "))
                Spacer()
                if book.state.post.flight?.letter == letter.id {
                    Text("On the air route").font(.system(size: 12, weight: .medium))
                }
            }.foregroundStyle(JournalInk.pine).font(.system(size: 15, weight: .semibold))
                .padding(13).background(JournalInk.margin, in: RoundedRectangle(cornerRadius: 8))
        }
        if let parent = book.original(of: letter) {
            JournalJump("In reply to \(parent.mailKind.lowercased()) \(parent.id)", .letter(parent.id), follow)
        } else if letter.replyTo != nil {
            JournalNote("The original letter is no longer in the recent record.")
        }
        ForEach(book.correspondence(for: letter.goal).filter { book.original(of: $0)?.id == letter.id }, id: \.id) { answer in
            JournalJump("Follow the reply from \(book.name(answer.sender))", .letter(answer.id), follow)
        }
        JournalRule()
        if let goal {
            let facts = book.records(for: goal.id, letter: letter.id)
            JournalLabel("Postal record")
            if facts.first?.tick != letter.start {
                JournalNote("The earliest entries have left the recent record.")
            }
            JournalPostTimeline(book: book, goal: goal, entries: facts)
        } else {
            JournalNote("The plan behind this item has left the recent record.")
        }
    }
}
