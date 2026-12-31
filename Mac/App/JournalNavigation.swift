import SwiftUI

enum JournalTab: String, CaseIterable {
    case live = "Live", chronicle = "Chronicle", families = "Families", trade = "Market", places = "Places"
    case stories = "Stories", ambitions = "Ambitions", post = "Post Office"
    case mind = "Mind", society = "Society", research = "Field Notes"

    var icon: String {
        switch self {
        case .live: return "pencil.line"
        case .chronicle: return "book"
        case .places: return "map"
        case .families: return "person.2"
        case .trade: return "basket"
        case .stories: return "text.book.closed"
        case .ambitions: return "flag"
        case .post: return "envelope"
        case .mind: return "brain.head.profile"
        case .society: return "bubble.left.and.bubble.right"
        case .research: return "magnifyingglass"
        }
    }
}

/// At the smallest window size keep every section visible by dropping
/// the decorative emblems before compromising the words.
struct JournalNavigation: View {
    @Binding var tab: JournalTab
    let refresh: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            ViewThatFits(in: .horizontal) {
                tabs(icons: true, spacing: 13).fixedSize()
                tabs(icons: true, spacing: 7).fixedSize()
                tabs(icons: false, spacing: 13).fixedSize()
                tabs(icons: false, spacing: 9).fixedSize()
                tabs(icons: false, spacing: 6).fixedSize()
            }
            Spacer(minLength: 0)
            Button(action: refresh) {
                Label("Refresh", systemImage: "arrow.clockwise").font(.system(size: 13, weight: .medium))
                    .foregroundStyle(JournalInk.pine).padding(.vertical, 6)
            }.fixedSize().buttonStyle(.plain).keyboardShortcut("r")
                .help("Refresh the journal. Only the Live page updates automatically.")
        }.padding(.horizontal, 24).background(JournalInk.paper)
    }

    private func tabs(icons: Bool, spacing: CGFloat) -> some View {
        HStack(spacing: spacing) {
            ForEach(JournalTab.allCases, id: \.self) { item in
                Button { tab = item } label: {
                    HStack(spacing: spacing < 10 ? 4 : 6) {
                        if icons {
                            Image(systemName: item.icon).font(.system(size: spacing < 10 ? 12 : 14))
                                .accessibilityHidden(true)
                        }
                        Text(item.rawValue)
                    }.font(.system(size: spacing == 6 ? 13 : 14, weight: .semibold))
                        .foregroundStyle(tab == item ? JournalInk.lacquer : JournalInk.indigo)
                        .frame(height: 50).contentShape(Rectangle())
                        .overlay(alignment: .bottom) {
                            if tab == item { Rectangle().fill(JournalInk.lacquer).frame(height: 3) }
                        }
                }.buttonStyle(.plain).accessibilityAddTraits(tab == item ? .isSelected : [])
            }
        }
    }
}
