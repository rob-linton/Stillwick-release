import SwiftUI

/// Each supporter has their own opinion. Older evidence can be replaced
/// after a project closes. Never infer a change by subtracting today's
/// rating from a default or by assuming a missing opinion was neutral.
struct JournalProjectTrust: View {
    let book: JournalBook
    let project: CollectiveProject

    var body: some View {
        let leader = project.leader
        let opinions = book.state.social.relationships.filter { $0.partner == leader.id }
        let people = project.supporters.filter { person in
            person.id != leader.id && opinions.contains { $0.actor == person.id }
        }
        if !people.isEmpty {
            JournalLabel("How supporters see " + leader.name)
            JournalNote("Current ratings out of 100. Other experiences can change them after the work is done.")
            Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 9) {
                GridRow {
                    Text("Supporter")
                    Text("Trust")
                    Text("Reliability")
                    Text("Last update")
                }.fontWeight(.semibold).foregroundStyle(JournalInk.pine)
                ForEach(people, id: \.id) { person in
                    if let tie = opinions.first(where: { $0.actor == person.id }) {
                        GridRow {
                            Text(person.name)
                            Text("\(tie.trust)")
                            Text("\(tie.reliability)")
                            Text(JournalBook.watched(tie.tick))
                        }.accessibilityElement(children: .combine)
                    }
                }
            }.font(.system(size: 13)).monospacedDigit()
        }
    }
}
