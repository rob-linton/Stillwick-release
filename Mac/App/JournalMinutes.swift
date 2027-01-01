import SwiftUI

extension CouncilEvent {
    var minuteSymbol: String {
        if changed { return "arrow.triangle.swap" }
        switch kind {
        case .vote: return "checkmark.square"
        case .argument: return "bubble.left.and.bubble.right"
        case .election: return "person.crop.circle.badge.checkmark"
        case .succession: return "person.2"
        case .enacted: return "scroll"
        case .review: return "chart.bar"
        case .departure: return "figure.walk"
        case .amendment: return "pencil.and.list.clipboard"
        case .question: return "questionmark.bubble"
        case .answer: return "text.bubble"
        case .abstention: return "minus.circle"
        }
    }
}

struct JournalMinuteLine: View {
    let event: CouncilEvent
    var compact = true

    var body: some View {
        HStack(alignment: .top, spacing: 11) {
            Image(systemName: event.minuteSymbol).foregroundStyle(event.changed ? JournalInk.lacquer : JournalInk.pine)
                .frame(width: 32, height: 32).background(JournalInk.margin, in: Circle())
                .overlay(Circle().stroke(JournalInk.edge)).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    JournalLabel(event.source, JournalInk.pine)
                    if event.changed { JournalLabel("Changed vote") }
                    Spacer(minLength: 8)
                    Text(JournalBook.watched(event.tick)).font(.caption).monospacedDigit().foregroundStyle(JournalInk.faint)
                }
                Text(compact ? event.headline : event.summary).font(JournalInk.prose(16)).fixedSize(horizontal: false, vertical: true)
            }
        }.frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle()).accessibilityElement(children: .combine)
    }
}

/// Minutes are grouped by the motion ID, even if voting continues over
/// several days, more than one thing happened at once or a topic returns.
struct JournalMinutes: View {
    let book: JournalBook
    @Binding var bookmark: JournalCommunityBookmark

    private var council: VillageCouncil { book.state.council }

    var body: some View {
        let history = council.events
        let motions = Dictionary(grouping: history, by: \.id)
        let order = motions.keys.sorted { (motions[$0]?.last?.tick ?? 0, $0) > (motions[$1]?.last?.tick ?? 0, $1) }
        let match = history.first { $0.tick == bookmark.tick && $0.choice != nil }
            ?? history.last { $0.tick == bookmark.tick }
        let chosen = bookmark.motion.flatMap { motions[$0] == nil ? nil : $0 }
        if let selected = chosen ?? match?.id ?? order.first, let entries = motions[selected] {
            JournalSplit {
                ScrollViewReader { reader in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 4) {
                            JournalLabel("Recent motions").padding(.horizontal, 12).padding(.bottom, 5)
                            ForEach(order, id: \.self) { id in
                                if let group = motions[id], let last = group.last {
                                    SocietyIndexRow(title: heading(group), detail: JournalBook.watched(last.tick),
                                                    selected: selected == id) { bookmark.trace(last.tick, motion: id) }
                                    .id(id)
                                }
                            }
                        }.padding(14)
                    }.onAppear { reader.scrollTo(selected) }
                }
            } page: {
                ScrollViewReader { reader in
                    ScrollView {
                        JournalDebate(book: book, bookmark: $bookmark, events: entries,
                                      title: heading(entries)).padding(20)
                    }.onAppear {
                        if let at = bookmark.tick, entries.last?.tick != at,
                           let index = Array(entries.reversed()).firstIndex(where: { $0.tick == at }) {
                            reader.scrollTo(index, anchor: .center)
                        }
                    }
                }.id(selected)
            }
        } else {
            SocietyEmpty(symbol: "scroll", title: "Council minutes",
                         explanation: "Refresh after a nomination or motion to read the arguments, votes and any changes of mind.")
        }
    }

    private func heading(_ group: [CouncilEvent]) -> String {
        if let motion = council.motion, motion.id == group.first?.id { return motion.title }
        if let repeal = group.first(where: { $0.choice == .repeal }), let rule = repeal.policy {
            return "End " + rule.title.lowercased()
        }
        if let title = group.last(where: { $0.policy != nil })?.policy?.title { return title }
        return group.first?.summary ?? "Council minutes"
    }
}

private struct JournalDebate: View {
    let book: JournalBook
    @Binding var bookmark: JournalCommunityBookmark
    let events: [CouncilEvent]
    let title: String

    var body: some View {
        let votes = events.filter { $0.choice != nil }
        let models = votes.filter { LanguageReading.models.contains($0.source) }.count
        let switches = votes.filter(\.changed).count
        VStack(alignment: .leading, spacing: 13) {
            JournalLabel("Retained minutes")
            Text(title).font(JournalInk.title(25)).fixedSize(horizontal: false, vertical: true)
            let decisions = votes.count == 1 ? "1 decision" : "\(votes.count) decisions"
            let changes = switches == 1 ? "1 changed vote" : "\(switches) changed votes"
            JournalNote("\(decisions)  ·  \(models) from local AI  ·  \(changes)")
            if let rule = events.last(where: { $0.policy != nil })?.policy {
                JournalCommunityLink(title: "Read the policy record") { bookmark.follow(rule) }
            }
            JournalRule()
            let rows = Array(events.reversed())
            ForEach(Array(rows.enumerated()), id: \.offset) { index, event in
                entry(event).id(index)
                JournalRule()
            }
        }
    }

    private func entry(_ event: CouncilEvent) -> some View {
        let decision = book.state.reflections.last {
            $0.kind == .council && $0.tick == event.tick && $0.actor == event.actor.id && event.choice != nil
        }
        return VStack(alignment: .leading, spacing: 5) {
            JournalMinuteLine(event: event, compact: false)
            if !event.note.isEmpty {
                let evidence = event.argument != nil ? "Public evidence  ·  " : ""
                JournalNote(evidence + event.note).padding(.leading, 43)
            }
            if let decision { JournalNote("Goal  ·  " + decision.aim.title).padding(.leading, 43) }
            if event.kind == .amendment, let condition = event.condition,
               !event.note.contains(condition.effect) && !event.note.contains(condition.cost) {
                JournalNote(condition.effect).padding(.leading, 43)
            }
            if event.choice != nil && book.state.council.hasProfile(event.actor) {
                JournalCommunityLink(title: "\(book.socialName(event.actor.id))’s current views") {
                    bookmark.views(of: event.actor)
                }.padding(.leading, 43)
            }
            if let evidence = decision?.policyEvidence {
                JournalPolicyForecast(evidence: evidence).padding(.top, 5)
            }
            let rest = event.options.filter { $0 != event.choice?.label }
            if !rest.isEmpty {
                JournalNote("Other options  ·  " + rest.joined(separator: "  /  ")).padding(.leading, 43)
            }
        }.padding(9).background(bookmark.tick == event.tick ? JournalInk.margin : .clear, in: RoundedRectangle(cornerRadius: 8))
    }
}
