import SwiftUI

struct JournalMindOutlook: View {
    let book: JournalBook
    let mind: ResidentMind

    var body: some View {
        let mood = mind.emotions
        VStack(alignment: .leading, spacing: 17) {
            intention
            if let forecast = book.state.outlook.summary(for: mind.person, lineage: book.state.lineage) {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Image(systemName: "moon.stars.fill").foregroundStyle(JournalInk.pine).accessibilityHidden(true)
                    Text(forecast).font(JournalInk.prose(15)).fixedSize(horizontal: false, vertical: true)
                }
            }
            JournalMindScale(title: "Feelings", values: [
                ("Joy", mood.joy), ("Loneliness", mood.loneliness), ("Worry", mood.worry),
                ("Grief", mood.grief), ("Satisfaction", mood.satisfaction), ("Frustration", mood.frustration)
            ])
            updates
        }
    }

    private var intention: some View {
        let plan = mind.intention
        return HStack(spacing: 16) {
            ZStack {
                Circle().stroke(JournalInk.edge, lineWidth: 4)
                Circle().trim(from: 0, to: CGFloat(plan.progress) / 100)
                    .stroke(JournalInk.pine, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(plan.progress)%").font(.system(size: 14, weight: .semibold)).monospacedDigit()
            }.frame(width: 56, height: 56).accessibilityElement(children: .ignore)
                .accessibilityLabel("Progress").accessibilityValue("\(plan.progress) percent")
            VStack(alignment: .leading, spacing: 4) {
                JournalLabel("Current intention")
                Text(plan.kind.title).font(JournalInk.title(23)).fixedSize(horizontal: false, vertical: true)
                let target = plan.target.map { "  ·  \(book.name($0))" } ?? ""
                JournalNote("Since \(JournalBook.date(plan.since))\(target)")
                if plan.stalled > 0 {
                    JournalNote(plan.stalled == 1 ? "One night without progress" : "\(plan.stalled) nights without progress")
                }
            }
        }.padding(.horizontal, 18).padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(JournalInk.margin, in: RoundedRectangle(cornerRadius: 10))
    }

    private var updates: some View {
        let events = book.state.minds.changes.reversed().filter { $0.person == mind.person }
        let entries = events.compactMap { $0.text(in: book.state.lineage) }
        return VStack(alignment: .leading, spacing: 10) {
            JournalRule()
            JournalLabel("Recent changes")
            if entries.isEmpty {
                JournalNote("No recent changes recorded for \(book.name(mind.person)).")
            }
            ForEach(Array(entries.enumerated()), id: \.offset) { entry in
                Text(entry.element).font(JournalInk.prose(15)).fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Saved scores use one common scale. Numerical labels remain visible
/// alongside the marks for visitors who cannot distinguish the colours.
struct JournalMindScale: View {
    let title: String
    let values: [(String, Int)]

    var body: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack {
                JournalLabel(title)
                Spacer()
                Text("0–100").font(.caption).foregroundStyle(JournalInk.faint)
            }
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 27), GridItem(.flexible())], spacing: 11) {
                ForEach(values, id: \.0) { name, value in
                    HStack(spacing: 10) {
                        Text(name).frame(width: 88, alignment: .leading)
                        GeometryReader { box in
                            Capsule().fill(JournalInk.margin)
                            Capsule().fill(JournalInk.pine)
                                .frame(width: box.size.width * CGFloat(value) / 100)
                        }.frame(height: 6).accessibilityHidden(true)
                        Text("\(value)").fontWeight(.semibold).monospacedDigit()
                            .frame(width: 27, alignment: .trailing)
                    }.font(.system(size: 13)).accessibilityElement(children: .combine)
                }
            }
        }
    }
}

struct JournalMindCharacter: View {
    let book: JournalBook
    let mind: ResidentMind

    var body: some View {
        let values = mind.values, traits = book.state.social.adapted(mind)
        VStack(alignment: .leading, spacing: 18) {
            JournalMindScale(title: "Personality today", values: [
                ("Generosity", traits.generosity), ("Sociability", traits.sociability), ("Curiosity", traits.curiosity),
                ("Loyalty", traits.loyalty), ("Caution", traits.caution), ("Ambition", traits.ambition)
            ])
            JournalLessons(book: book, person: mind.person)
            JournalRule()
            JournalMindScale(title: "Values", values: [
                ("Family", values.family), ("Security", values.security), ("Friendship", values.friendship),
                ("Community", values.community), ("Mastery", values.mastery)
            ])
            JournalRule()
            JournalNote("Personality can change with experience. Values describe what matters to this resident. Each score has its own scale.")
        }
    }
}
