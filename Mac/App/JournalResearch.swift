import SwiftUI

struct JournalResearch: View {
    let book: JournalBook
    let aiEnabled: Bool
    @Binding var encounter: Int?
    let follow: (JournalDestination) -> Void
    @State private var witness = Person.tea

    var body: some View {
        JournalSplit {
            ScrollView {
                VStack(alignment: .leading, spacing: 15) {
                    JournalLabel("Field notes")
                    Text("How does memory shape behaviour?").font(JournalInk.title(24))
                        .fixedSize(horizontal: false, vertical: true)
                    JournalNote("Local models can guide a gift of bread, a tea invitation, a visit or a longer plan.")
                    JournalNote("A separate rule lets the baker share bread in winter after remembering a lesson from the last three market days.")
                    JournalRule()
                    Label(aiEnabled ? "Local AI allowed" : "Local AI off", systemImage: "cpu")
                        .font(.system(size: 14, weight: .semibold)).foregroundStyle(JournalInk.pine)
                    JournalNote("This setting applies to future choices. Village rules take over if the model misses a decision.")
                }.padding(22).frame(maxWidth: .infinity, alignment: .leading)
            }
        } page: {
            ScrollView {
                VStack(alignment: .leading, spacing: 15) {
                    JournalChoice(book: book, selected: $encounter)
                    if let goal = book.state.post.goals.last {
                        JournalLabel("Latest ambition")
                        Text(book.wish(goal)).font(JournalInk.title(23))
                            .fixedSize(horizontal: false, vertical: true)
                        Text("\(goal.choiceSource)  ·  \(JournalBook.stamp(goal.day, goal.start))")
                            .font(.system(size: 13, weight: .semibold)).foregroundStyle(JournalInk.pine)
                        JournalNote("The choice on record is the original plan. Later delays, flights and deliveries follow the village rules.")
                        JournalJump("Follow this plan", .ambition(goal.id), follow)
                        JournalRule()
                    }
                    JournalHelp(book: book)
                    JournalLabel("Latest tea invitation")
                    if let choice = book.invitation, let outcome = book.teaOutcome {
                        Text(outcome).font(JournalInk.title(25)).fixedSize(horizontal: false, vertical: true)
                        let local = choice.provider == TeaRanker.version
                        Text("\(local ? "On-device model" : "Village rules")  ·  Market day \(choice.day)  ·  \(choice.provider)")
                            .font(.system(size: 13, weight: .semibold)).foregroundStyle(JournalInk.pine)
                        if !book.sources.isEmpty {
                            Text("Memories on record for this choice").font(.headline)
                            observations(book.sources)
                        }
                        JournalNote(evidenceNote(choice))
                    } else {
                        Text("Waiting for an invitation").font(JournalInk.title(24))
                        JournalNote("Check back after evening tea. This page shows the latest recorded invitation and any memories that still survive.")
                    }
                    JournalRule()
                    HStack {
                        JournalLabel("A neighbour remembers")
                        Spacer()
                        Picker("Witness", selection: $witness) {
                            ForEach(Person.allCases, id: \.self) { role in
                                Text(book.resident(role)?.name ?? "Resident").tag(role)
                            }
                        }.labelsHidden().fixedSize()
                    }
                    let known = book.state.neighbourhood.society.memories.known(to: witness)
                    if known.isEmpty { JournalNote("No recent memories remain for this resident.") }
                    else { observations(known.reversed()) }
                    JournalNote("Each resident keeps up to six accounts. A market day counts a day watched, even when the family calendar skips to another season.")
                }.padding(.horizontal, 30).padding(.vertical, 22)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func evidenceNote(_ choice: Invitation) -> String {
        if choice.evidence.isEmpty { return "No eyewitness memories were cited for this choice." }
        let kept = book.sources.count
        if kept == 0 { return "All cited memories have faded. Only the invitation remains." }
        return "The keeper still recalls \(kept) of \(choice.evidence.count) memories cited at the time. Which memory mattered most remains an open question."
    }

    private func observations(_ facts: [Recollection]) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            ForEach(facts, id: \.mark) { fact in
                HStack(alignment: .firstTextBaseline, spacing: 15) {
                    Text("Day \(fact.day)").font(.system(size: 12, weight: .medium))
                        .foregroundStyle(JournalInk.pine)
                    Text(book.account(fact)).font(JournalInk.prose(15)).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}
