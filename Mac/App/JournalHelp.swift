import SwiftUI

struct JournalHelp: View {
    let book: JournalBook

    var body: some View {
        if let help = book.state.neighbourhood.society.help {
            JournalLabel("The baker’s midday choice")
            Text(outcome(help)).font(JournalInk.title(23)).fixedSize(horizontal: false, vertical: true)
            Text("\(help.modelled ? "On-device model" : "Village rules")  ·  Market day \(help.day)  ·  \(help.provider)")
                .font(.system(size: 13, weight: .semibold)).foregroundStyle(JournalInk.pine)
            if help.cartDelayed { JournalNote("The cart was out of service when the baker decided.") }
            let facts = book.state.neighbourhood.society.memories.known(to: .baker)
                .filter { help.evidence.contains($0.mark) }
            if !facts.isEmpty {
                Text("What the baker remembered").font(.headline)
                ForEach(facts, id: \.mark) { fact in
                    Text("Day \(fact.day)   ·   " + book.account(fact)).font(JournalInk.prose(15))
                }
                JournalNote("These memories were available to the model. The record cannot tell us which one changed the choice.")
            } else if !help.evidence.isEmpty {
                JournalNote("The baker’s recollections from this decision have faded.")
            }
            JournalRule()
        }
    }

    private func outcome(_ choice: HelpChoice) -> String {
        guard let role = choice.recipient else { return "The baker chose to stay at the oven." }
        let name = book.resident(Person(role))?.name ?? "the \(role.role.journalName)"
        let date = book.state.date
        if date.day == choice.day && (date.hour < 12 || date.hour == 12 && date.minute < 30) {
            return "The baker put a loaf aside for \(name)."
        }
        return "The baker brought \(name) a loaf."
    }
}
