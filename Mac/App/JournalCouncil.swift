import SwiftUI

/// The names on the left belong to the current term. Historical votes
/// retain the identities recorded at the time, including former residents.
struct JournalCouncil: View {
    let book: JournalBook
    let bundle: Bundle
    @Binding var bookmark: JournalCommunityBookmark
    let openFamily: (Int) -> Void
    private var council: VillageCouncil { book.state.council }

    var body: some View {
        JournalSplit {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    JournalLabel("Representatives")
                    if council.seats.isEmpty {
                        JournalNote("No seats are filled. A nominee can decline to stand.")
                    }
                    ForEach(council.seats, id: \.person.id) { seat in
                        member(seat)
                        JournalRule()
                    }
                    if !council.seats.isEmpty {
                        JournalNote("Select a representative’s portrait to visit their family record.")
                    }
                }.padding(18).frame(maxWidth: .infinity, alignment: .leading)
            }
        } page: {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    introduction
                    if let motion = council.motion {
                        JournalCouncilVotes(supporters: motion.supporters, opponents: motion.opponents,
                                            abstainers: motion.abstainers)
                        JournalCouncilTalks(talks: motion.talks, sponsor: motion.sponsor, brief: true)
                        if let rule = motion.policy {
                            JournalCommunityLink(title: "Explore the proposed change") { bookmark.follow(rule) }
                        }
                    }
                    if let rule = council.term {
                        HStack {
                            JournalLabel("In force", JournalInk.pine)
                            JournalCommunityLink(title: rule.policy.title) { bookmark.follow(rule.policy) }
                            Spacer(minLength: 0)
                            JournalNote("Review on day \(rule.reviewDay)")
                        }
                    }
                    JournalRule()
                    HStack {
                        JournalLabel("Latest minutes")
                        Spacer()
                        if let recent = council.events.last {
                            JournalCommunityLink(title: "All deliberations") { bookmark.trace(recent.tick, motion: recent.id) }
                        }
                    }
                    if council.events.isEmpty {
                        JournalNote("The first nomination or policy proposal will appear here. Refresh after the next village morning.")
                    }
                    ForEach(Array(council.events.suffix(8).reversed().enumerated()), id: \.offset) { _, event in
                        Button { bookmark.trace(event.tick, motion: event.id) } label: {
                            JournalMinuteLine(event: event)
                        }.buttonStyle(.plain)
                    }
                }.padding(20)
            }
        }
    }

    private func member(_ seat: CouncilSeat) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                if let person = book.people[seat.person.id] {
                    Button { openFamily(person.id) } label: {
                        JournalPortrait(person: person, day: book.state.lineage.day, bundle: bundle, width: 46)
                    }.buttonStyle(.plain).accessibilityLabel("Visit \(seat.person.name)’s family record")
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(book.socialName(seat.person.id)).font(JournalInk.title(21))
                    Text("Confidence  ·  \(seat.confidence)%").font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(JournalInk.pine).monospacedDigit()
                }
            }
            GeometryReader { box in
                Capsule().fill(JournalInk.edge.opacity(0.65))
                    .overlay(alignment: .leading) {
                        Capsule().fill(JournalInk.pine)
                            .frame(width: box.size.width * CGFloat(seat.confidence) / 100)
                    }
            }.frame(height: 4).accessibilityHidden(true)
            let start = VillageDate(ticks: seat.elected).day
            let end = VillageDate(ticks: seat.expires).day
            JournalNote("Term  ·  Days \(start)–\(end)")
            if !seat.backers.isEmpty {
                JournalNote("Backed by " + seat.backers.map(\.name).joined(separator: ", "))
            }
            if council.hasProfile(seat.person) {
                JournalCommunityLink(title: "Civic views") { bookmark.views(of: seat.person) }
            }
            if let event = council.events.last(where: { $0.id == seat.id && $0.kind == .election }) {
                JournalCommunityLink(title: "Election record") { bookmark.trace(event.tick, motion: seat.id) }
            }
        }
    }

    private var introduction: some View {
        let motion = council.motion
        let title = motion?.title ?? council.policy?.title ?? "Village council"
        let context = motion.map { "Raised by " + $0.sponsor.name + "  ·  " + JournalBook.watched($0.opened) }
            ?? council.policy?.effect ?? "Residents can nominate neighbours and question the rules for public work."
        return HStack(spacing: 15) {
            Image(systemName: motion?.kind == .challenge ? "person.2.badge.minus" : "building.columns.fill")
                .font(.system(size: 26, weight: .medium)).foregroundStyle(JournalInk.silk)
                .frame(width: 54, height: 54).overlay(Circle().stroke(JournalInk.gold))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 5) {
                JournalLabel(motion == nil ? (council.policy == nil ? "Community" : "Current policy") : "Under discussion", JournalInk.silk)
                Text(title).font(JournalInk.title(27))
                Text(context).font(JournalInk.prose(15)).fixedSize(horizontal: false, vertical: true)
            }.foregroundStyle(JournalInk.paper)
            Spacer(minLength: 0)
        }.padding(16).background(JournalInk.indigo, in: RoundedRectangle(cornerRadius: 10))
    }
}
