import SwiftUI

struct JournalCommitments: View {
    let book: JournalBook
    @State private var choice: Int?

    var body: some View {
        let list = book.state.social.commitments.sorted { ($0.updated, $0.id) > ($1.updated, $1.id) }
        if let current = list.first(where: { $0.id == choice }) ?? list.first {
            JournalSplit {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 5) {
                        JournalLabel("Arrangements").padding(.leading, 10).padding(.bottom, 6)
                        ForEach(list, id: \.id) { item in
                            SocietyIndexRow(title: people(item),
                                            detail: item.activity.promiseTitle + "  ·  " + item.status.label,
                                            selected: current.id == item.id) { choice = item.id }
                        }
                    }.padding(14)
                }
            } page: {
                detail(current)
            }
        } else {
            SocietyEmpty(symbol: "calendar", title: "No arrangements yet",
                         explanation: "When one neighbour makes a proposal, follow it through the reply, booking and outcome.")
        }
    }

    private func people(_ item: SocialCommitment) -> String {
        book.socialName(item.actor) + " & " + book.socialName(item.partner)
    }

    private func detail(_ item: SocialCommitment) -> some View {
        let trail = book.state.social.events.reversed().filter { $0.id == item.id }
        let story = book.state.stories.history.first {
            $0.tick == item.due && $0.cast == item.performers && $0.kind == item.activity
        }
        return ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 6) {
                        JournalLabel(people(item))
                        Text(item.activity.promiseTitle).font(JournalInk.title(27))
                    }
                    Spacer()
                    JournalLabel(item.status.label, JournalInk.silk)
                        .padding(.horizontal, 12).padding(.vertical, 8)
                        .background(JournalInk.indigo, in: Capsule())
                }
                JournalRule()
                if let story, item.status == .kept {
                    Label(story.dateline, systemImage: "mappin.and.ellipse")
                        .font(.callout.weight(.semibold)).foregroundStyle(JournalInk.pine)
                }
                if trail.isEmpty {
                    JournalNote("Last updated on \(JournalBook.watched(item.updated)). The earlier steps have left the recent record.")
                }
                ForEach(Array(trail.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: 13) {
                        Image(systemName: step.status.symbol).foregroundStyle(JournalInk.pine)
                            .frame(width: 30, height: 30)
                            .background(JournalInk.margin, in: Circle()).accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 5) {
                            HStack {
                                JournalLabel(step.status.label, index == 0 ? JournalInk.lacquer : JournalInk.pine)
                                Spacer()
                                Text(JournalBook.watched(step.tick)).font(.caption).monospacedDigit()
                                    .foregroundStyle(JournalInk.faint)
                            }
                            Text(book.summary(of: step))
                                .font(JournalInk.prose(16)).lineSpacing(2)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }.accessibilityElement(children: .combine)
                }
            }.padding(22)
        }.id(item.id)
    }
}

extension CommitmentStatus {
    var symbol: String {
        switch self {
        case .kept: return "checkmark.seal"
        case .proposed: return "bubble.left"
        case .accepted: return "hand.thumbsup"
        case .scheduled: return "calendar"
        case .deferred: return "clock.arrow.circlepath"
        case .declined, .expired, .departed, .broken: return "minus.circle"
        }
    }
}
