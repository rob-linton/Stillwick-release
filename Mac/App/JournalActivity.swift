import SwiftUI

/// Retained decisions and a point-in-time reading have different horizons.
struct JournalActivity: View {
    let book: JournalBook
    let performance: AIPerformance?
    let showProposal: (Int) -> Void
    let showCouncil: (Int) -> Void

    var body: some View {
        let town = book.state
        let commitments = town.social.commitments
        ScrollView {
            VStack(spacing: 0) {
                HStack {
                    JournalLabel("At refresh")
                    JournalPerformance(reading: .constant(performance))
                    Spacer()
                    JournalNote("For continuous readings, open Live.")
                }.padding(.horizontal, 25).padding(.vertical, 12)
                JournalRule()
                if performance?.enabled == true && performance?.reading.language != nil {
                    JournalLanguage(reading: .constant(performance), snapshot: true)
                } else {
                    JournalNote("No language model measurement at this refresh.")
                        .padding(.vertical, 11)
                    JournalRule()
                }
                if let gpu = performance?.reading.gpu, performance?.enabled == true {
                    HStack(spacing: 12) {
                        JournalLabel("GPU forecast", JournalInk.pine)
                        Text("Batch \(gpu.batch)  ·  " + String(format: "%.3f ms", Double(gpu.microseconds) / 1000))
                            .font(.system(size: 13, weight: .semibold)).monospacedDigit()
                        Spacer()
                        JournalNote("Estimated within four seasons  ·  \(gpu.goalPercent)% of open goals")
                    }.padding(.horizontal, 25).padding(.vertical, 9)
                        .help("This measures one Metal forecast batch. The percentage estimates how many goals villagers may reach.")
                        .accessibilityElement(children: .combine)
                    JournalRule()
                }
                HStack {
                    stat("decision", town.reflections.count)
                    stat("public line", town.reflections.filter { $0.line != nil }.count)
                    stat("open arrangement", commitments.filter { $0.status.open }.count)
                    stat("kept", commitments.filter { $0.status == .kept }.count, plural: "kept")
                    stat("report", town.social.knowledge.count)
                }.padding(.horizontal, 25).padding(.vertical, 10)
                JournalRule()
                LazyVStack(alignment: .leading, spacing: 11) {
                    JournalLabel("Recent decisions  ·  retained records")
                    if town.reflections.isEmpty {
                        JournalNote("The first accepted local decision will appear here.")
                    }
                    ForEach(town.reflections.reversed(), id: \.tick) { record in
                        decision(record)
                        JournalRule()
                    }
                }.padding(.horizontal, 25).padding(.vertical, 15).frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func stat(_ label: String, _ count: Int, plural: String? = nil) -> some View {
        HStack(spacing: 6) {
            Text("\(count)").font(JournalInk.title(20)).foregroundStyle(JournalInk.pine)
            Text(count == 1 ? label : plural ?? label + "s")
                .font(.system(size: 13, weight: .medium)).foregroundStyle(JournalInk.faint)
        }.fixedSize().frame(maxWidth: .infinity).accessibilityElement(children: .combine)
    }

    private func decision(_ row: CognitionRecord) -> some View {
        let item = row.kind == .civic || row.kind == .council ? nil : book.state.social.commitments.last {
            $0.id == row.tick || $0.agreement == row.tick || $0.id == row.agreement ||
                ($0.status == .declined && $0.updated == row.tick && $0.partner == row.actor && $0.actor == row.partner)
        }
        let goal = book.state.social.plans.first { $0.actor == row.actor && $0.tick == row.tick }
        return HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(row.model).fontWeight(.semibold).foregroundStyle(JournalInk.pine)
                Text(JournalBook.watched(row.tick)).monospacedDigit().foregroundStyle(JournalInk.faint)
            }.font(.system(size: 13)).frame(width: 145, alignment: .leading)
            VStack(alignment: .leading, spacing: 5) {
                Text(book.reflectionText(row) ?? "\(book.name(row.actor))  ·  \(row.kind.title)")
                    .font(JournalInk.prose(16)).fixedSize(horizontal: false, vertical: true)
                if row.kind == .council {
                    if let evidence = row.policyEvidence {
                        JournalNote("Policy forecast  ·  " + evidence.summary)
                    }
                    if book.councilDecision(row) != nil {
                        Button { showCouncil(row.tick) } label: {
                            Label("Read the deliberation", systemImage: "arrow.right.circle")
                                .font(.callout).foregroundStyle(JournalInk.pine)
                        }.buttonStyle(.plain).help("Open the decision in Community")
                    } else {
                        JournalNote("The detailed minutes have left the recent history.")
                    }
                } else if row.kind == .civic {
                    if let project = book.state.collective.projects.first(where: { $0.id == row.agreement }) {
                        Button { showProposal(project.id) } label: {
                            Label(project.kind.title + "  ·  " + project.status.journalLabel, systemImage: "arrow.right.circle")
                                .font(.callout).foregroundStyle(JournalInk.pine)
                        }.buttonStyle(.plain).help("Open the history in Places → Proposals")
                    } else if row.stance == .civicWait && row.considered?.contains(.civicPropose) == true {
                        JournalNote("No proposal opened.")
                    } else {
                        JournalNote("This proposal has left the recent history.")
                    }
                } else if let item {
                    JournalNote(item.activity.promiseTitle + "  ·  " + item.status.label + " on " + JournalBook.watched(item.updated))
                } else if let goal {
                    JournalNote(goal.aim.title + "  ·  \(goal.progress)% complete")
                } else {
                    JournalNote("Follow-up  ·  " + row.aim.title)
                }
            }
        }.accessibilityElement(children: row.kind == .civic || row.kind == .council ? .contain : .combine)
    }
}
