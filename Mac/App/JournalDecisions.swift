import SwiftUI

/// A choice, the alternatives available at that time and the eventual
/// outcome share one reading order even if another resident stepped in.
struct JournalDecisions: View {
    let book: JournalBook
    let bundle: Bundle
    @State private var selection: Int?

    var body: some View {
        let trails = book.state.social.commitments.map { JournalDecisionTrail($0, book: book) }.sorted {
            if $0.turns.isEmpty != $1.turns.isEmpty { return !$0.turns.isEmpty }
            return ($0.updated, $0.item.id) > ($1.updated, $1.item.id)
        }
        if let current = trails.first(where: { $0.item.id == selection }) ?? trails.first {
            JournalSplit {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 5) {
                        JournalLabel("Decisions").padding(.leading, 10).padding(.bottom, 5)
                        ForEach(trails, id: \.item.id) { trail in
                            let item = trail.item
                            let count = trail.turns.count
                            let label = count == 0 ? item.activity.promiseTitle :
                                count == 1 ? "1 reply" : "\(count) turns"
                            SocietyIndexRow(title: book.socialName(item.actor) + " & " + book.socialName(item.partner),
                                            detail: label + "  ·  " + item.status.label,
                                            selected: item.id == current.item.id) { selection = item.id }
                        }
                    }.padding(14)
                }
            } page: {
                ScrollView {
                    VStack(alignment: .leading, spacing: 15) {
                        opening(current)
                        if current.steps.first?.tick != current.item.id {
                            JournalNote("The opening decision has left the recent history. Last recorded status on " +
                                        JournalBook.watched(current.item.updated) + ".")
                        }
                        ForEach(Array(current.steps.enumerated()), id: \.offset) { _, step in
                            entry(step)
                        }
                        JournalNote("Options come from the choices available at the time. A goal records an intention. Only a completed meeting confirms a delivery or payment.")
                    }.padding(20)
                }.id(current.item.id)
            }
        } else {
            SocietyEmpty(symbol: "arrow.triangle.branch", title: "How plans change",
                         explanation: "When a villager makes a proposal, follow the choices each neighbour faced and what happened next.")
        }
    }

    private func opening(_ trail: JournalDecisionTrail) -> some View {
        let item = trail.item
        return HStack(spacing: 14) {
            if let person = book.state.lineage.person(item.actor) {
                JournalPortrait(person: person, day: book.state.lineage.day, bundle: bundle, width: 56)
                    .id(person.id)
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    JournalLabel(book.socialName(item.actor) + " & " + book.socialName(item.partner), JournalInk.silk)
                    Spacer(minLength: 6)
                    JournalLabel(item.status.label, JournalInk.silk)
                }
                Text(item.activity.promiseTitle).font(JournalInk.title(24))
                if let headline = trail.headline {
                    Text(headline).font(.callout).fixedSize(horizontal: false, vertical: true)
                }
            }.foregroundStyle(JournalInk.paper)
        }.padding(14).background(JournalInk.indigo, in: RoundedRectangle(cornerRadius: 10))
    }

    private func entry(_ step: JournalDecisionTrail.Step) -> some View {
        let colour = step.setback ? JournalInk.lacquer : JournalInk.pine
        return HStack(alignment: .top, spacing: 12) {
            Image(systemName: step.mark).foregroundStyle(colour)
                .frame(width: 31, height: 31).background(JournalInk.margin, in: Circle())
                .overlay(Circle().stroke(JournalInk.edge)).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 7) {
                HStack {
                    JournalLabel(step.title, colour)
                    if let row = step.decision {
                        Text("·  " + row.model).font(.caption).foregroundStyle(JournalInk.faint)
                    }
                    Spacer()
                    Text(JournalBook.watched(step.tick)).font(.caption).monospacedDigit().foregroundStyle(JournalInk.faint)
                }
                Text(step.text).font(JournalInk.prose(16)).lineSpacing(2).fixedSize(horizontal: false, vertical: true)
                if let row = step.decision {
                    JournalNote("\(book.socialName(row.actor))’s goal  ·  \(row.aim.title)")
                    if let memory = row.evidence {
                        JournalNote("Memory  ·  \(memory.kind.title)  ·  \(JournalBook.watched(memory.tick))")
                    }
                }
                if !step.alternatives.isEmpty {
                    JournalNote("Other options  ·  " + step.alternatives.joined(separator: "  /  "))
                }
                JournalRule().padding(.top, 4)
            }
        }.accessibilityElement(children: .combine)
    }
}
