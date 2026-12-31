import SwiftUI

enum JournalCommunityPage: String, CaseIterable {
    case council = "Council", views = "Civic views", policies = "Policies"
    case health = "Community health", minutes = "Deliberations"
}

/// A selection is a reference into the current snapshot. It must never
/// become a vote, an instruction to the worker or a new state subscription.
struct JournalCommunityBookmark {
    var page = JournalCommunityPage.council
    var policy: CouncilPolicy?
    var tick: Int?
    var motion: Int?
    var day: Int?
    var resident: Int?
    var archive = false

    mutating func views(of resident: PlacePerson) {
        self.resident = resident.id
        page = .views
    }

    mutating func trace(_ at: Int, motion: Int? = nil) {
        tick = at
        self.motion = motion
        page = .minutes
    }

    mutating func follow(_ policy: CouncilPolicy, archive: Bool = false) {
        self.policy = policy
        self.archive = archive
        page = .policies
    }
}

struct JournalCommunity: View {
    let book: JournalBook
    let bundle: Bundle
    @Binding var bookmark: JournalCommunityBookmark
    let openFamily: (Int) -> Void

    var body: some View {
        VStack(spacing: 0) {
            Picker("Community", selection: $bookmark.page) {
                ForEach(JournalCommunityPage.allCases, id: \.self) { page in
                    Text(page.rawValue).tag(page)
                }
            }.pickerStyle(.segmented).labelsHidden().frame(maxWidth: 690)
                .padding(.horizontal, 22).padding(.vertical, 13)
                .frame(maxWidth: .infinity).background(JournalInk.margin)
            JournalRule()
            switch bookmark.page {
            case .council:
                JournalCouncil(book: book, bundle: bundle, bookmark: $bookmark, openFamily: openFamily)
            case .views:
                JournalCivicViews(book: book, bundle: bundle, bookmark: $bookmark, openFamily: openFamily)
            case .policies:
                JournalPolicies(council: book.state.council, bookmark: $bookmark)
            case .health:
                JournalCommunityHealth(council: book.state.council, selection: $bookmark.day)
            case .minutes:
                JournalMinutes(book: book, bookmark: $bookmark)
            }
        }
    }
}

struct JournalCommunityLink: View {
    let title: String
    let follow: () -> Void

    var body: some View {
        Button(action: follow) {
            HStack(spacing: 5) {
                Text(title)
                Image(systemName: "arrow.right.circle").accessibilityHidden(true)
            }.font(.system(size: 13, weight: .semibold))
                .foregroundStyle(JournalInk.pine).contentShape(Rectangle())
        }.buttonStyle(.plain)
    }
}

struct JournalCouncilVotes: View {
    let supporters, opponents: [PlacePerson]
    var abstainers = [PlacePerson]()

    var body: some View {
        let total = supporters.count + opponents.count
        VStack(alignment: .leading, spacing: 7) {
            if total > 0 {
                GeometryReader { bounds in
                    ZStack(alignment: .leading) {
                        Capsule().fill(JournalInk.lacquer)
                        Rectangle().fill(JournalInk.pine)
                            .frame(width: bounds.size.width * CGFloat(supporters.count) / CGFloat(total))
                    }.clipShape(Capsule())
                }.frame(height: 5).accessibilityHidden(true)
            }
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                column("In favour", supporters, JournalInk.pine)
                column("Against", opponents, JournalInk.lacquer)
                if !abstainers.isEmpty {
                    column("Abstained", abstainers, JournalInk.faint)
                }
            }
        }
    }

    private func column(_ text: String, _ people: [PlacePerson], _ colour: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(text + "  ·  " + String(people.count))
                .font(.system(size: 13, weight: .semibold)).foregroundStyle(colour)
            if !people.isEmpty {
                JournalNote(people.map(\.name).joined(separator: ", "))
            }
        }.frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
    }
}
