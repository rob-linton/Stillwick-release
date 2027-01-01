import SwiftUI

/// Show the residents with recorded activity first. Keep the rest in the
/// index so the difference between an empty record and an absent person is clear.
struct JournalResidents: View {
    let book: JournalBook
    let section: SocietySection
    @Binding var selection: Int?

    var body: some View {
        let ledger = book.state.social
        let ids = section == .plans ? ledger.plans.map(\.actor) : ledger.knowledge.map(\.actor)
        let counts = ids.reduce(into: [Int: Int]()) { $0[$1, default: 0] += 1 }
        let progress = section == .plans ? ledger.plans.reduce(into: [Int: Int]()) {
            $0[$1.actor, default: 0] += $1.progress
        } : [:]
        let people = book.state.lineage.people.sorted {
            if progress[$0.id, default: 0] != progress[$1.id, default: 0] {
                return progress[$0.id, default: 0] > progress[$1.id, default: 0]
            }
            return (-(counts[$0.id] ?? 0), $0.name, $0.id) < (-(counts[$1.id] ?? 0), $1.name, $1.id)
        }
        let focus = people.first(where: { $0.id == selection }) ?? people.first
        JournalSplit {
            ScrollViewReader { scroll in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 4) {
                        JournalLabel("Villagers  ·  \(people.count)").padding(.leading, 10).padding(.bottom, 6)
                        ForEach(people, id: \.id) { person in
                            let count = counts[person.id, default: 0]
                            let unit = section == .plans ? "plan" : "report"
                            let detail = "\(count) " + unit + (count == 1 ? "" : "s")
                            SocietyIndexRow(title: book.socialName(person.id), detail: detail,
                                            selected: focus?.id == person.id) { selection = person.id }
                                .id(person.id)
                        }
                    }.padding(14)
                }.onChange(of: focus?.id, initial: true) {
                    if let focus { scroll.scrollTo(focus.id) }
                }
            }
        } page: {
            if let focus {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(alignment: .firstTextBaseline, spacing: 14) {
                            Text(book.socialName(focus.id)).font(JournalInk.title(28))
                            JournalLabel(book.role(of: focus))
                        }
                        JournalRule()
                        if section == .plans {
                            JournalObjectives(book: book, person: focus.id)
                        } else {
                            JournalKnowledge(book: book, person: focus.id)
                        }
                    }.padding(22)
                }.id(focus.id)
            }
        }
    }
}

private struct JournalObjectives: View {
    let book: JournalBook
    let person: Int

    var body: some View {
        let plans = book.state.social.plans.filter { $0.actor == person }
        if plans.isEmpty {
            JournalNote("No personal plans have been recorded for \(book.name(person)) yet.")
        }
        ForEach(PlanHorizon.allCases, id: \.self) { horizon in
            if let item = plans.last(where: { $0.horizon == horizon }) {
                HStack(alignment: .center, spacing: 14) {
                    Label(horizon.title, systemImage: horizon.symbol).font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(JournalInk.pine).frame(width: 118, alignment: .leading)
                    VStack(alignment: .leading, spacing: 5) {
                        Text(item.aim.title).font(JournalInk.title(19))
                            .fixedSize(horizontal: false, vertical: true)
                        let who = item.target.map { book.socialName($0) + "  ·  " } ?? ""
                        Text(who + "Set on " + JournalBook.watched(item.tick))
                            .font(.system(size: 12)).foregroundStyle(JournalInk.faint)
                    }
                    Spacer(minLength: 0)
                    VStack(alignment: .trailing, spacing: 5) {
                        Text("\(item.progress)%").font(.callout.weight(.semibold)).monospacedDigit()
                        ProgressView(value: Double(item.progress), total: 100)
                            .progressViewStyle(.linear).frame(width: 70).accessibilityLabel("Progress")
                    }
                }.padding(.vertical, 4).accessibilityElement(children: .combine)
                JournalRule()
            }
        }
        if !plans.isEmpty {
            JournalNote("Progress comes from recorded events. Plans can change while earlier arrangements are still in the diary.")
        }
        if let mind = book.state.minds.mind(person) {
            let values = book.state.social.values(mind)
            JournalMindScale(title: "What matters to \(book.name(person)) today", values: [
                ("Security", values.security), ("Fairness", values.fairness),
                ("Curiosity", values.curiosity), ("Belonging", values.belonging),
                ("Tradition", values.tradition), ("Ambition", values.ambition),
                ("Independence", values.independence)
            ])
            JournalNote("These current priorities help shape a choice. See Mind → Character for the experiences that changed this villager.")
        }
    }
}

private extension PlanHorizon {
    var title: String {
        switch self {
        case .today: return "Today"
        case .week: return "This week"
        case .season: return "This season"
        }
    }

    var symbol: String {
        switch self {
        case .today: return "sun.max"
        case .week: return "calendar"
        case .season: return "leaf"
        }
    }
}
