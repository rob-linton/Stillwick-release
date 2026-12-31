import SwiftUI

/// The profile describes the resident now. A past change and its evidence
/// keep their original values, even if a later experience reversed them.
struct JournalCivicViews: View {
    let book: JournalBook
    let bundle: Bundle
    @Binding var bookmark: JournalCommunityBookmark
    let openFamily: (Int) -> Void

    private var council: VillageCouncil { book.state.council }

    var body: some View {
        let history = Dictionary(grouping: council.outlook?.changes ?? [], by: \.resident.id)
        let residents = (council.outlook?.profiles ?? []).map(\.resident).sorted { lhs, rhs in
            let a = history[lhs.id]?.last?.tick ?? -1
            let b = history[rhs.id]?.last?.tick ?? -1
            return (-a, lhs.name, lhs.id) < (-b, rhs.name, rhs.id)
        }
        let focus = residents.first { $0.id == bookmark.resident } ?? residents.first
        if let focus, let profile = council.outlook?.profile(focus.id) {
            JournalSplit {
                ScrollViewReader { reader in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 4) {
                            JournalLabel("Residents  ·  \(residents.count)").padding(.horizontal, 12).padding(.bottom, 5)
                            ForEach(residents, id: \.id) { resident in
                                let recent = history[resident.id]?.last
                                let detail = recent.map { "\($0.value.title)  ·  \($0.before) → \($0.after)" }
                                SocietyIndexRow(title: book.socialName(resident.id), detail: detail ?? "No recent change",
                                                selected: focus == resident) { bookmark.views(of: resident) }
                                    .id(resident.id)
                            }
                        }.padding(14)
                    }.onChange(of: focus.id, initial: true) { reader.scrollTo(focus.id) }
                }
            } page: {
                ScrollView {
                    let changes = history[focus.id] ?? []
                    VStack(alignment: .leading, spacing: 14) {
                        introduction(focus)
                        JournalPriorities(profile: profile, changes: changes)
                        JournalRule()
                        JournalLabel("What changed")
                        if changes.isEmpty {
                            JournalNote("No recent changes to these priorities are on record. Refresh after the next debate or policy review.")
                        }
                        ForEach(Array(changes.reversed().enumerated()), id: \.offset) { _, change in
                            memory(change)
                            JournalRule()
                        }
                    }.padding(20)
                }.id(focus.id)
            }
        } else {
            SocietyEmpty(symbol: "person.2", title: "Civic views",
                         explanation: "There are no individual records in this snapshot. Refresh after residents have considered village life.")
        }
    }

    private func introduction(_ resident: PlacePerson) -> some View {
        HStack(spacing: 14) {
            if let person = book.people[resident.id] {
                Button { openFamily(person.id) } label: {
                    JournalPortrait(person: person, day: book.state.lineage.day, bundle: bundle, width: 54)
                }.buttonStyle(.plain).accessibilityLabel("Visit \(resident.name)’s family record")
            }
            VStack(alignment: .leading, spacing: 4) {
                JournalLabel("Civic priorities", JournalInk.silk)
                Text(book.socialName(resident.id)).font(JournalInk.title(26))
            }
            Spacer(minLength: 4)
            if let event = council.events.last(where: { $0.actor == resident && $0.choice != nil }) {
                Button { bookmark.trace(event.tick, motion: event.id) } label: {
                    Label("Latest decision", systemImage: "scroll")
                        .font(.system(size: 13, weight: .semibold)).foregroundStyle(JournalInk.silk)
                }.buttonStyle(.plain)
            }
        }.padding(.horizontal, 16).padding(.vertical, 12).foregroundStyle(JournalInk.paper)
            .background(JournalInk.indigo, in: RoundedRectangle(cornerRadius: 10))
    }

    private func memory(_ change: BeliefChange) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                JournalLabel(change.origin, JournalInk.pine)
                Spacer()
                Text(JournalBook.watched(change.tick)).font(.caption).monospacedDigit().foregroundStyle(JournalInk.faint)
            }
            HStack(alignment: .firstTextBaseline) {
                Text(change.value.title).font(JournalInk.title(19))
                Text("\(change.before) → \(change.after)").font(.system(size: 15, weight: .semibold))
                    .monospacedDigit().foregroundStyle(change.after > change.before ? JournalInk.pine : JournalInk.lacquer)
            }.accessibilityElement(children: .combine)
            Text(change.text).font(JournalInk.prose(15)).fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 16) {
                if let teacher = change.teacher, council.hasProfile(teacher) {
                    JournalCommunityLink(title: "\(book.socialName(teacher.id))’s views") { bookmark.views(of: teacher) }
                }
                if let policy = change.policy {
                    JournalCommunityLink(title: policy.title) {
                        bookmark.follow(policy, archive: change.source == .institutional)
                    }
                }
            }
        }
    }
}

private struct JournalPriorities: View {
    let profile: CivicProfile
    let changes: [BeliefChange]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            LazyVGrid(columns: Array(repeating: .init(.flexible(), spacing: 18), count: 3), spacing: 14) {
                ForEach(PoliticalValue.allCases, id: \.self) { value in
                    measure(value, score: profile.score(value))
                }
            }
            JournalNote("Priorities run from 0 to 100. Arrows show the latest change.")
        }
    }

    private func measure(_ value: PoliticalValue, score: Int) -> some View {
        let latest = changes.last { $0.value == value }
        return VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 4) {
                Text(value.title).font(.system(size: 13, weight: .medium)).lineLimit(1).minimumScaleFactor(0.85)
                Spacer(minLength: 0)
                if let latest {
                    Image(systemName: latest.after > latest.before ? "arrow.up" : "arrow.down")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(latest.after > latest.before ? JournalInk.pine : JournalInk.lacquer)
                }
                Text("\(score)").font(.system(size: 14, weight: .semibold)).monospacedDigit()
            }
            GeometryReader { box in
                Capsule().fill(JournalInk.edge.opacity(0.58))
                    .overlay(alignment: .leading) {
                        Capsule().fill(JournalInk.pine).frame(width: box.size.width * CGFloat(score) / 100)
                    }
            }.frame(height: 5)
        }.accessibilityElement(children: .ignore).accessibilityLabel(value.title)
            .accessibilityValue("\(score) out of 100" + (latest.map { ", last change from \($0.before) to \($0.after)" } ?? ""))
    }
}

extension VillageCouncil {
    func hasProfile(_ person: PlacePerson) -> Bool {
        outlook?.profile(person.id)?.resident == person
    }
}
