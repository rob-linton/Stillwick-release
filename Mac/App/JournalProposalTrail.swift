import SwiftUI

/// The project retains a compact summary longer than individual turns.
/// Never reconstruct earlier votes from the current list of supporters.
struct JournalProposalTrail: View {
    let book: JournalBook
    let project: CollectiveProject

    var body: some View {
        let history = book.state.collective.events.filter { $0.id == project.id }
        HStack {
            JournalLabel("How it unfolded")
            Spacer()
            JournalNote("Opened " + JournalBook.watched(project.opened))
        }
        if history.first?.tick != project.opened {
            JournalNote("The first entries have left the recent history. Last update on " + JournalBook.watched(project.updated) + ".")
        }
        // Several contributors can be charged at the same tick.
        ForEach(Array(history.enumerated()), id: \.offset) { _, event in
            entry(event)
        }
        if project.status == .completed {
            JournalProjectTrust(book: book, project: project)
        }
    }

    private func entry(_ event: CollectiveEvent) -> some View {
        let receipt = book.state.reflections.last {
            $0.kind == .civic && $0.tick == event.tick && $0.actor == event.actor.id &&
                $0.agreement == project.id && event.choice != nil
        }
        return HStack(alignment: .top, spacing: 11) {
            Image(systemName: event.symbol).foregroundStyle(JournalInk.pine)
                .frame(width: 31, height: 31).background(JournalInk.margin, in: Circle())
                .overlay(Circle().stroke(JournalInk.edge)).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    JournalLabel(event.actor.name, JournalInk.pine)
                    Text(event.source).font(.caption).foregroundStyle(JournalInk.faint)
                    Spacer()
                    Text(JournalBook.watched(event.tick)).font(.caption).monospacedDigit().foregroundStyle(JournalInk.faint)
                }
                Text(event.actor.name + " " + event.action + ".")
                    .font(JournalInk.prose(16)).fixedSize(horizontal: false, vertical: true)
                if !event.note.isEmpty && event.note != project.reason { JournalNote(event.note) }
                if let receipt { JournalNote("Goal  ·  " + receipt.aim.title) }
                let others = event.options.filter { $0 != event.choice?.label }
                if !others.isEmpty { JournalNote("Other options  ·  " + others.joined(separator: "  /  ")) }
                JournalRule().padding(.top, 4)
            }
        }.accessibilityElement(children: .combine)
    }
}

private extension CollectiveEvent {
    var symbol: String {
        switch choice {
        case .propose: return "lightbulb"
        case .back: return "hand.thumbsup"
        case .object: return "hand.thumbsdown"
        case .fund: return "banknote"
        case .supply: return "shippingbox"
        case .work: return "hammer"
        case .withdraw: return "arrow.uturn.backward"
        case .wait: return "clock"
        case .postpone: return "calendar.badge.clock"
        case .agree: return "calendar.badge.checkmark"
        case .decline: return "calendar.badge.minus"
        case nil: return "list.bullet.clipboard"
        }
    }
}
