import SwiftUI

enum JournalTab: String, CaseIterable {
    case chronicle = "Chronicle", families = "Families", trade = "Market", research = "Field Notes"

    var icon: String {
        switch self {
        case .chronicle: return "book"
        case .families: return "person.2"
        case .trade: return "basket"
        case .research: return "magnifyingglass"
        }
    }
}

struct JournalView: View {
    let book: JournalBook
    let panorama: CGImage?
    let aiEnabled: Bool
    let refresh: () -> Void
    var bundle: Bundle = .main
    @State var tab: JournalTab = .chronicle
    @State var selection: Int?
    @State var filter = JournalFilter.all
    @State var chapter = JournalChapter.home
    @State private var quarter: Int?
    @State private var encounter: Int?
    private var day: Int { book.state.lineage.day }

    var body: some View {
        VStack(spacing: 0) {
            masthead
            navigation
            JournalRule()
            if !book.complete {
                Text("The archive is unavailable. Showing current residents and recent events only.")
                    .font(.callout).padding(8).foregroundStyle(JournalInk.lacquer)
            }
            switch tab {
            case .chronicle:
                JournalChronicle(book: book, quarter: $quarter, filter: $filter, inspect: inspect) { id in
                    selection = id
                    chapter = .home
                    tab = .families
                }
            case .families:
                JournalFamilies(book: book, selection: $selection, bundle: bundle, chapter: $chapter, inspect: inspect)
            case .trade:
                JournalMarket(book: book)
            case .research:
                JournalResearch(book: book, aiEnabled: aiEnabled, encounter: $encounter)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .foregroundStyle(JournalInk.indigo)
        .background(JournalInk.paper)
        .tint(JournalInk.pine)
        .environment(\.colorScheme, .light)
    }

    private func inspect(_ id: Int) {
        encounter = id
        tab = .research
    }

    private var masthead: some View {
        ZStack(alignment: .leading) {
            JournalInk.indigo
            if let panorama {
                GeometryReader { box in
                    Image(decorative: panorama, scale: 1)
                        .resizable().scaledToFill()
                        .frame(width: box.size.width, height: box.size.height)
                        .clipped()
                }
            }
            LinearGradient(stops: [
                .init(color: JournalInk.indigo.opacity(0.99), location: 0),
                .init(color: JournalInk.indigo.opacity(0.91), location: 0.29),
                .init(color: JournalInk.indigo.opacity(0.6), location: 0.45),
                .init(color: JournalInk.indigo.opacity(0), location: 0.72)
            ], startPoint: .leading, endPoint: .trailing)
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 10) {
                    JournalLabel("Stillwick", JournalInk.silk)
                    Rectangle().fill(JournalInk.gold).frame(width: 42, height: 1)
                    Image(systemName: book.state.season.emblem)
                        .font(.system(size: 14, weight: .medium)).foregroundStyle(JournalInk.silk)
                }
                Text("Village Journal").font(.custom("Baskerville-SemiBoldItalic", size: 47))
                    .foregroundStyle(JournalInk.paper)
                Text(JournalBook.date(day)).font(JournalInk.prose(17)).foregroundStyle(JournalInk.silk)
            }.padding(.leading, 32)
        }.frame(height: 158).clipped().overlay(alignment: .bottom) {
            Rectangle().fill(JournalInk.gold).frame(height: 2)
        }
    }

    private var navigation: some View {
        HStack(spacing: 28) {
            ForEach(JournalTab.allCases, id: \.self) { item in
                Button { tab = item } label: {
                    Label(item.rawValue, systemImage: item.icon).font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(tab == item ? JournalInk.lacquer : JournalInk.indigo)
                        .frame(height: 50).contentShape(Rectangle())
                        .overlay(alignment: .bottom) {
                            if tab == item { Rectangle().fill(JournalInk.lacquer).frame(height: 3) }
                        }
                }.buttonStyle(.plain).accessibilityAddTraits(tab == item ? .isSelected : [])
            }
            Spacer()
            Button(action: refresh) {
                Label("Refresh", systemImage: "arrow.clockwise").font(.system(size: 13, weight: .medium))
                    .foregroundStyle(JournalInk.pine).padding(.vertical, 6)
            }.buttonStyle(.plain).keyboardShortcut("r").help("Read the village again. This page stays still until refreshed.")
        }.padding(.horizontal, 30).background(JournalInk.paper)
    }
}
