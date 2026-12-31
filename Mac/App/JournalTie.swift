import SwiftUI

/// The scale describes a single direction. Reserve a neutral dash for
/// attraction when the two people aren't eligible for courtship.
struct JournalTie: View {
    let book: JournalBook
    let focus: SocialTie
    let reciprocal: Bool
    let reverse: () -> Void

    var body: some View {
        let actor = book.socialName(focus.actor), other = book.socialName(focus.partner)
        let history = book.state.social.events.reversed().filter {
            let party = [$0.actor, $0.partner, $0.helper]
            return party.contains(focus.actor) && party.contains(focus.partner)
        }
        ScrollView {
            VStack(alignment: .leading, spacing: 13) {
                HStack {
                    Text("\(actor)  →  \(other)").font(JournalInk.title(24))
                        .accessibilityLabel("How \(actor) sees \(other)")
                    Spacer(minLength: 0)
                    if reciprocal {
                        Button(action: reverse) { Label("Reverse", systemImage: "arrow.left.arrow.right") }
                            .help("See how \(other) feels about \(actor)")
                    }
                }
                HStack {
                    JournalLabel("Out of 100", JournalInk.pine)
                    Spacer()
                    JournalNote(JournalBook.watched(focus.tick))
                }
                let eligible = SocialLedger.eligible(focus.actor, focus.partner, in: book.state.lineage)
                Grid(horizontalSpacing: 24, verticalSpacing: 10) {
                    GridRow { score("Trust", focus.trust); score("Familiarity", focus.familiarity) }
                    GridRow { score("Reliability", focus.reliability); score("Gratitude", focus.gratitude) }
                    GridRow { score("Respect", focus.respect); score("Resentment", focus.resentment) }
                    GridRow { score("Affection", focus.affection); score("Loyalty", focus.loyalty) }
                    GridRow { score("Compatibility", focus.compatibility); score("Attraction", eligible ? focus.attraction : nil) }
                }
                JournalRule()
                let view = book.state.social.inference(focus.actor, about: focus.partner, at: book.state.elapsed)
                JournalLabel("Current expectations")
                Grid(horizontalSpacing: 24, verticalSpacing: 10) {
                    GridRow { score("Caution", view.caution); score("Affinity", view.affinity) }
                    GridRow { score("Repair", view.repair); score("Reliability", view.reliability) }
                }
                JournalNote("These estimates describe how \(actor) weighs another meeting with \(other).")
                JournalRule()
                JournalLabel("Shared history")
                if history.isEmpty {
                    JournalNote("No recent arrangements between these two.")
                }
                ForEach(Array(history.enumerated()), id: \.offset) { _, event in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(event.status.label).fontWeight(.semibold)
                            Spacer()
                            Text(JournalBook.watched(event.tick)).monospacedDigit()
                        }.foregroundStyle(JournalInk.pine).font(.callout)
                        Text(book.summary(of: event))
                            .font(JournalInk.prose(15)).fixedSize(horizontal: false, vertical: true)
                    }.accessibilityElement(children: .combine)
                }
            }.padding(19)
        }
    }

    private func score(_ name: String, _ score: Int?) -> some View {
        HStack(spacing: 5) {
            Text(name).font(.system(size: 13, weight: .medium)).foregroundStyle(JournalInk.faint)
                .fixedSize(horizontal: true, vertical: false)
            GeometryReader { track in
                if let score {
                    Capsule().fill(JournalInk.edge.opacity(0.4))
                    Capsule().fill(name == "Resentment" ? JournalInk.lacquer : JournalInk.pine)
                        .frame(width: track.size.width * CGFloat(score) / 100)
                }
            }.frame(height: 4)
            Text(score.map(String.init) ?? "—").font(.system(size: 13, weight: .semibold))
                .monospacedDigit().frame(width: 27, alignment: .trailing)
        }.accessibilityElement(children: .combine)
    }
}
