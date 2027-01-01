import SwiftUI

/// Equal-sized groups of completed reviews, newest at the right. This is
/// descriptive history. Each rule may have a different public target.
struct JournalReviewGroup {
    let first, last: Int
    let hits, count: Int
    var fraction: Double { Double(hits) / Double(count) }
    var label: String { "Days \(first) to \(last). \(hits) of \(count) targets met." }

    static func groups(_ lessons: [HistoricalFinding]) -> [Self] {
        let complete = lessons.filter { !$0.early }.sorted { $0.tick < $1.tick }
        let size = max(1, (complete.count + 11) / 12)
        return stride(from: 0, to: complete.count, by: size).map { i in
            let end = min(complete.count, i + size)
            let rows = complete[i..<end]
            return Self(first: VillageDate(ticks: complete[i].tick).day,
                        last: VillageDate(ticks: complete[end - 1].tick).day,
                        hits: rows.filter(\.success).count, count: rows.count)
        }
    }
}

struct JournalPublicHistory: View {
    let book: JournalBook
    @Binding var selection: JournalStudyBookmark
    let showPolicy: (CouncilPolicy) -> Void

    var body: some View {
        let history = book.state.council.research?.lessons ?? []
        let records = history.reversed().filter { selection.filter == nil || selection.filter == $0.policy }
        JournalSplit {
            VStack(spacing: 0) {
                Picker("Policy", selection: $selection.filter) {
                    Text("All policies").tag(nil as CouncilPolicy?)
                    ForEach(CouncilPolicy.allCases, id: \.self) { Text($0.title).tag(Optional($0)) }
                }.labelsHidden().padding(.horizontal, 16).padding(.top, 14)
                if let first = records.first {
                    let id = records.first { $0.id == selection.lesson }?.id ?? first.id
                    JournalStudyIndex(title: "Trial records", records: records, key: \.id,
                                      focus: id, choose: { selection.lesson = $0 }) { item in
                        let result = item.early ? "Ended early" : (item.success ? "Met target" : "Missed target")
                        return (item.policy.title, "Day \(VillageDate(ticks: item.tick).day)  ·  " + result)
                    }
                }
            }
        } page: {
            if let item = records.first(where: { $0.id == selection.lesson }) ?? records.first {
                ScrollView {
                    VStack(alignment: .leading, spacing: 15) {
                        StudyHeading(symbol: "books.vertical", heading: "Review  ·  " + JournalBook.watched(item.tick),
                                     title: item.policy.title + (item.condition.map { " + " + $0.title } ?? ""),
                                     detail: "Sponsored by " + item.sponsor.name)
                        if item.early {
                            JournalNote("The trial ended early. Its partial result does not enter the target history.")
                        } else {
                            JournalLabel(item.success ? "Met the public target" : "Missed the public target",
                                         item.success ? JournalInk.pine : JournalInk.lacquer)
                            HStack(alignment: .top, spacing: 10) {
                                measure(String(format: "%.1f", Double(item.closed) / 2), "Closed site-hours")
                                measure(String(item.jobs), "Jobs finished")
                                measure(String(item.shortages), "Household shortfalls")
                                measure(String(item.transfers), "Repeat payments")
                            }
                        }
                        HStack(spacing: 20) {
                            JournalCommunityLink(title: "Policy record") { showPolicy(item.policy) }
                            if book.state.council.research?.profile(item.sponsor.id) != nil {
                                JournalCommunityLink(title: item.sponsor.name + "’s assessments") {
                                    selection.person(item.sponsor.id)
                                }
                            }
                        }
                        JournalRule()
                        HistoryPlot(groups: JournalReviewGroup.groups(records), filter: selection.filter)
                    }.padding(20).frame(maxWidth: .infinity, alignment: .leading)
                }.id(item.id)
            } else {
                SocietyEmpty(symbol: "books.vertical", title: "No reviews in this selection",
                             explanation: "Select another policy or refresh after the village evaluates a trial.")
            }
        }
    }

    private func measure(_ value: String, _ title: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value).font(JournalInk.title(23)).foregroundStyle(JournalInk.pine)
            Text(title).font(.caption).foregroundStyle(JournalInk.faint)
                .fixedSize(horizontal: false, vertical: true)
        }.frame(maxWidth: .infinity, alignment: .leading).accessibilityElement(children: .combine)
    }
}

private struct HistoryPlot: View {
    let groups: [JournalReviewGroup]
    let filter: CouncilPolicy?

    var body: some View {
        if let first = groups.first, let last = groups.last {
            let hits = groups.reduce(0) { $0 + $1.hits }, n = groups.reduce(0) { $0 + $1.count }
            VStack(alignment: .leading, spacing: 9) {
                JournalLabel("Target history  ·  " + (filter?.title ?? "All policies"))
                Text("\(hits) of \(n) completed " + (n == 1 ? "trial met its goal" : "trials met their goals"))
                    .font(JournalInk.title(19))
                HStack(alignment: .bottom, spacing: 6) {
                    ForEach(Array(groups.enumerated()), id: \.offset) { _, group in
                        VStack(spacing: 4) {
                            Text("\(group.hits)/\(group.count)").font(.system(size: 11)).monospacedDigit()
                            RoundedRectangle(cornerRadius: 4).fill(JournalInk.edge.opacity(0.5))
                                .frame(height: 52).overlay(alignment: .bottom) {
                                    RoundedRectangle(cornerRadius: 4).fill(JournalInk.pine).frame(height: group.fraction * 52)
                                }
                        }.frame(maxWidth: 76).accessibilityElement(children: .ignore)
                            .accessibilityLabel(group.label).help(group.label)
                    }
                }
                JournalNote("Day \(first.first) to day \(last.last). Each bar shows the share of targets met, from oldest to newest. Conditions and goals vary across trials.")
            }.padding(14).frame(maxWidth: .infinity, alignment: .leading)
                .background(JournalInk.margin, in: RoundedRectangle(cornerRadius: 9))
        }
    }
}
