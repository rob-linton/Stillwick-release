import SwiftUI

struct JournalKnowledge: View {
    let book: JournalBook
    let person: Int

    var body: some View {
        let reports = book.state.social.knowledge.reversed().filter { $0.actor == person }
        if reports.isEmpty {
            JournalNote("No reports from other villagers have reached \(book.name(person)) yet.")
        } else {
            JournalNote("Confidence measures how much weight \(book.name(person)) gives a report. It can fall when the story passes through another person.")
        }
        ForEach(Array(reports.enumerated()), id: \.offset) { _, fact in
            VStack(alignment: .leading, spacing: 9) {
                HStack {
                    let tag = fact.source == fact.witness ? "From a witness" : "Retold"
                    JournalLabel(tag)
                    Spacer()
                    Label("\(fact.confidence)% confidence", systemImage: "waveform")
                        .font(.system(size: 13, weight: .semibold)).foregroundStyle(JournalInk.pine)
                }
                Text(report(fact)).font(JournalInk.prose(17)).lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
                provenance("Witness", person: fact.witness, tick: fact.origin)
                provenance("Heard from", person: fact.source, tick: fact.tick)
            }.padding(.vertical, 4)
            JournalRule()
        }
    }

    private func report(_ fact: SocialFact) -> String {
        let a = book.socialName(fact.subject)
        let b = book.socialName(fact.witness)
        switch fact.kind {
        case .gave: return "\(a) helped \(b)."
        case .received: return "\(a) received help from \(b)."
        case .lesson: return "\(a) and \(b) shared a lesson."
        case .company: return "\(a) and \(b) spent time together."
        case .rivalry: return "An exchange between \(a) and \(b) disappointed \(b)."
        default: return fact.kind.title
        }
    }

    private func provenance(_ role: String, person: Int, tick: Int) -> some View {
        HStack {
            Text(role).frame(width: 84, alignment: .leading)
            Text(book.socialName(person)).fontWeight(.semibold).foregroundStyle(JournalInk.indigo)
            Spacer()
            Text(JournalBook.watched(tick)).monospacedDigit()
        }.font(.system(size: 13)).foregroundStyle(JournalInk.faint)
            .accessibilityElement(children: .combine)
    }
}
