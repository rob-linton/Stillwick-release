import SwiftUI

/// The original field notes stay reachable from Chronicle links and by
/// name. Selections hold only stable identifiers, never a copy of a vote.
enum StudySection: String, CaseIterable {
    case inquiries = "Inquiries", residents = "Residents", forecasts = "Forecasts"
    case lessons = "Archive", notes = "Field Notes"
}

struct JournalStudyBookmark {
    var page = StudySection.inquiries
    var inquiry: Int?
    var resident: Int?
    var experiment = StudyExperiment.ballots
    var ballot: Int?
    var cart: Int?
    var lesson: Int?
    var filter: CouncilPolicy?

    mutating func person(_ id: Int) {
        resident = id
        page = .residents
    }
}

struct JournalStudy: View {
    let book: JournalBook
    let bundle: Bundle
    let aiEnabled: Bool
    @Binding var selection: JournalStudyBookmark
    @Binding var encounter: Int?
    let follow: (JournalDestination) -> Void
    let showPolicy: (CouncilPolicy) -> Void

    var body: some View {
        VStack(spacing: 0) {
            Picker("Research", selection: $selection.page) {
                ForEach(StudySection.allCases, id: \.self) { page in
                    Text(page.rawValue).tag(page)
                }
            }.pickerStyle(.segmented).labelsHidden().frame(maxWidth: 670)
                .padding(.horizontal, 22).padding(.vertical, 13)
                .frame(maxWidth: .infinity).background(JournalInk.margin)
            JournalRule()
            switch selection.page {
            case .inquiries:
                JournalInquiry(book: book, selection: $selection, showPolicy: showPolicy)
            case .residents:
                JournalTrackRecord(book: book, bundle: bundle, selection: $selection, follow: follow,
                                   showPolicy: showPolicy)
            case .forecasts:
                JournalAlternatives(council: book.state.council, selection: $selection, showPolicy: showPolicy)
            case .lessons:
                JournalPublicHistory(book: book, selection: $selection, showPolicy: showPolicy)
            case .notes:
                JournalResearch(book: book, aiEnabled: aiEnabled, encounter: $encounter, follow: follow)
            }
        }
    }
}

/// Keep the focus on one dated record even after new reports arrive.
struct JournalStudyIndex<Record>: View {
    let title: String
    let records: [Record]
    let key: KeyPath<Record, Int>
    let focus: Int
    let choose: (Int) -> Void
    let label: (Record) -> (String, String)

    var body: some View {
        ScrollViewReader { reader in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 2) {
                    JournalLabel(title + "  ·  " + String(records.count)).padding(.horizontal, 10).padding(.vertical, 6)
                    ForEach(records, id: key) { record in
                        let id = record[keyPath: key]
                        let (name, detail) = label(record)
                        SocietyIndexRow(title: name, detail: detail, selected: id == focus) { choose(id) }.id(id)
                    }
                }.padding(14)
            }.onChange(of: focus, initial: true) { reader.scrollTo(focus) }
        }
    }
}

struct StudyHeading: View {
    let symbol, heading, title, detail: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: symbol).font(.system(size: 22)).foregroundStyle(JournalInk.silk)
                .frame(width: 46, height: 46).overlay(Circle().stroke(JournalInk.gold))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                JournalLabel(heading, JournalInk.silk)
                Text(title).font(JournalInk.title(24))
                Text(detail).font(.system(size: 13, weight: .medium)).monospacedDigit()
            }.fixedSize(horizontal: false, vertical: true)
        }.padding(16).frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(JournalInk.paper).background(JournalInk.indigo, in: RoundedRectangle(cornerRadius: 10))
            .accessibilityElement(children: .combine)
    }
}
