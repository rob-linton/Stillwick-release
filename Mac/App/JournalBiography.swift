import SwiftUI

struct JournalBiography: View {
    let book: JournalBook
    let person: Villager
    let follow: (Int) -> Void
    @State private var workOnly = false

    var body: some View {
        let history = book.history(of: person.id)
        let shown = workOnly ? history.filter {
            $0.subject == person.id && [.lesson, .retirement, .succession].contains($0.kind)
        } : history
        HStack {
            JournalLabel("Life & gatherings")
            Spacer()
            Toggle("Training & career only", isOn: $workOnly)
                .toggleStyle(.checkbox).font(.system(size: 13, weight: .medium))
        }
        JournalEvents(book: book, rows: shown.map(JournalEntry.milestone), follow: follow)
    }
}
