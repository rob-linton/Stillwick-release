import SwiftUI

/// Show the recorded choice and its follow-up purpose. Neither a cited
/// memory nor an accepted plan establishes that an event took place.
struct JournalMindPlans: View {
    let book: JournalBook
    let mind: ResidentMind

    var body: some View {
        let plans = book.state.thoughts.reversed().filter { $0.actor == mind.person }
        VStack(alignment: .leading, spacing: 16) {
            if plans.isEmpty {
                Text("Plans for \(book.name(mind.person))").font(JournalInk.title(25))
                JournalNote("No recent plans from the local language model for this resident.")
                if !book.state.thoughts.isEmpty {
                    JournalNote("A bookmark beside a resident’s name marks a recorded plan.")
                }
            } else {
                ForEach(Array(plans.enumerated()), id: \.offset) { index, plan in
                    if index != 0 { JournalRule() }
                    entry(plan)
                }
                JournalNote("A plan can guide a later choice. It does not guarantee that a meeting or delivery took place.")
            }
        }
    }

    private func entry(_ plan: ThoughtRecord) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                JournalLabel("Local plan  ·  " + plan.model)
                Spacer(minLength: 0)
                JournalNote(stamp(plan.tick))
            }
            Text(plan.action).font(JournalInk.title(24))
                .fixedSize(horizontal: false, vertical: true)
            HStack(alignment: .firstTextBaseline, spacing: 9) {
                Image(systemName: "arrow.turn.down.right").accessibilityHidden(true)
                Text("Follow-up").font(.system(size: 13, weight: .semibold))
                Text(plan.aim.title).font(JournalInk.prose(15)).fixedSize(horizontal: false, vertical: true)
            }.foregroundStyle(JournalInk.pine)
            JournalNote(plan.changed ? "The language model changed the planner’s choice."
                                     : "The language model agreed with the planner’s choice.")
            if !plan.evidence.isEmpty {
                VStack(alignment: .leading, spacing: 7) {
                    JournalLabel("Memories considered", JournalInk.pine)
                    ForEach(plan.evidence, id: \.self) { tick in
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            Text(stamp(tick)).font(.system(size: 12, weight: .medium))
                                .monospacedDigit().foregroundStyle(JournalInk.faint)
                            Text(context(tick, plan)).font(JournalInk.prose(14))
                        }.accessibilityElement(children: .combine)
                    }
                }.padding(.horizontal, 14).padding(.vertical, 11)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(JournalInk.margin, in: RoundedRectangle(cornerRadius: 8))
            }
        }
    }

    private func stamp(_ tick: Int) -> String {
        let date = VillageDate(ticks: tick)
        return String(format: "Day %d  ·  %02d:%02d", date.day, date.hour, date.minute)
    }

    private func context(_ tick: Int, _ plan: ThoughtRecord) -> String {
        // An unrelated encounter can survive at the same time as a
        // forgotten memory. Do not substitute its details for the source.
        let matches = mind.memories.filter { $0.tick == tick && plan.matches($0, in: book.state) }
        guard matches.count == 1, let record = matches.first else {
            return matches.isEmpty ? "Details no longer retained" : "Several memories at this time"
        }
        let place = record.site.flatMap { id in book.state.places.sites.first { $0.id == id } }
        let detail = record.other.map { "  ·  " + book.name($0) } ?? ""
        return (place?.kind.title ?? record.kind.title) + detail
    }
}
