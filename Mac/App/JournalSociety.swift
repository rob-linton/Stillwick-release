import SwiftUI

enum SocietySection: String, CaseIterable {
    case conversations = "Conversations", decisions = "Decisions", plans = "Personal Plans", commitments = "Commitments"
    case relationships = "Relationships", knowledge = "Knowledge", activity = "AI Activity"
}

/// A single snapshot keeps the conversations, reports and measurements
/// consistent while someone traces the history of an arrangement.
struct JournalSociety: View {
    let book: JournalBook
    let bundle: Bundle
    @Binding var page: SocietySection
    @Binding var selection: Int?
    let sample: AIPerformance?
    let showCouncil: (Int) -> Void
    let showProposal: (Int) -> Void

    var body: some View {
        VStack(spacing: 0) {
            Picker("Explore village life", selection: $page) {
                ForEach(SocietySection.allCases, id: \.self) { section in
                    Text(section.rawValue).tag(section)
                }
            }.pickerStyle(.segmented).labelsHidden().frame(maxWidth: .infinity)
                .padding(.horizontal, 22).padding(.vertical, 13)
                .background(JournalInk.margin)
            JournalRule()
            switch page {
            case .conversations: JournalConversationPage(book: book, bundle: bundle)
            case .decisions: JournalDecisions(book: book, bundle: bundle)
            case .commitments: JournalCommitments(book: book)
            case .relationships: JournalConnections(book: book, bundle: bundle, selection: $selection)
            case .plans, .knowledge:
                JournalResidents(book: book, section: page, selection: $selection)
            case .activity: JournalActivity(book: book, performance: sample, showProposal: showProposal,
                                            showCouncil: showCouncil)
            }
        }
    }
}

extension JournalBook {
    static func watched(_ tick: Int) -> String {
        let date = VillageDate(ticks: tick)
        return "Day \(date.day)" + String(format: "  ·  %02d:%02d", date.hour, date.minute)
    }

    /// Retain the original ID even when two residents share a name.
    func socialName(_ id: Int) -> String {
        let name = name(id)
        let ambiguous = state.lineage.people.contains { $0.name == name && $0.id != id }
        return ambiguous ? "\(name) (\(id + 1))" : name
    }
}

struct SocietyEmpty: View {
    let symbol, title, explanation: String

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: symbol).font(.system(size: 24)).foregroundStyle(JournalInk.pine)
            Text(title).font(JournalInk.title(24))
            JournalNote(explanation).multilineTextAlignment(.center).frame(maxWidth: 430)
        }.padding(24).frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// Consistent keyboard-accessible selection and focus in all three indexes.
struct SocietyIndexRow: View {
    let title, detail: String
    let selected: Bool
    let choose: () -> Void

    var body: some View {
        Button(action: choose) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.system(size: 14, weight: .semibold))
                    Text(detail).font(.system(size: 12))
                        .foregroundStyle(selected ? JournalInk.silk : JournalInk.faint)
                }.fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if selected {
                    Image(systemName: "chevron.right").font(.caption.bold())
                        .foregroundStyle(JournalInk.silk).accessibilityHidden(true)
                }
            }.padding(.vertical, 9).padding(.horizontal, 12)
                .foregroundStyle(selected ? JournalInk.paper : JournalInk.indigo)
                .background(selected ? JournalInk.indigo : .clear, in: RoundedRectangle(cornerRadius: 7))
                .contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityAddTraits(selected ? .isSelected : [])
    }
}
