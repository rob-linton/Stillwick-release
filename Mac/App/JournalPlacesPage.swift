import SwiftUI

/// A snapshot page. A reader can stay with one place without losing
/// their position when the village or the Live column moves on.
struct JournalPlacesPage: View {
    enum Chapter: String, CaseIterable {
        case places = "Places", proposals = "Proposals", projects = "Projects", legacy = "Legacy"
    }
    let book: JournalBook
    let bundle: Bundle
    @Binding var chapter: Chapter
    @Binding var proposal: Int?
    @State var focus: Int?

    var body: some View {
        VStack(spacing: 0) {
            Picker("Place details", selection: $chapter) {
                ForEach(Chapter.allCases, id: \.self) { item in Text(item.rawValue).tag(item) }
            }.pickerStyle(.segmented).labelsHidden().frame(maxWidth: .infinity)
                .padding(.horizontal, 22).padding(.vertical, 13).background(JournalInk.margin)
            JournalRule()
            if chapter == .proposals {
                JournalProposals(book: book, bundle: bundle, selection: $proposal)
            } else {
                addresses
            }
        }
    }

    @ViewBuilder private var addresses: some View {
        let sites = book.state.places.sites
        if let chosen = sites.first(where: { $0.id == focus }) ?? sites.first {
            JournalSplit {
                ScrollView {
                    VStack(alignment: .leading, spacing: 8) {
                        JournalLabel("Around Stillwick").padding(.bottom, 7)
                        ForEach(sites, id: \.id) { site in
                            Button { focus = site.id } label: {
                                HStack(spacing: 11) {
                                    Image(systemName: site.kind.emblem).frame(width: 20)
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(site.kind.title).font(.system(size: 14, weight: .medium))
                                        Text(site.street.panel.rawValue).font(.system(size: 12))
                                            .opacity(0.82)
                                    }
                                }.frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, 11).padding(.vertical, 8)
                                    .foregroundStyle(chosen.id == site.id ? JournalInk.paper : JournalInk.indigo)
                                    .background(chosen.id == site.id ? JournalInk.pine : .clear,
                                                in: RoundedRectangle(cornerRadius: 7))
                                    .contentShape(Rectangle())
                            }.buttonStyle(.plain)
                        }
                    }.padding(18)
                }
            } page: {
                ScrollView {
                    VStack(alignment: .leading, spacing: 15) {
                        HStack(spacing: 20) {
                            if let stamp = PlaceInk(chosen, season: book.state.season).still(
                                hour: book.state.date.hour, minute: book.state.date.minute, lit: chosen.lit) {
                                Image(decorative: stamp, scale: 1).resizable().scaledToFit()
                                    .frame(width: 126, height: 120)
                            }
                            VStack(alignment: .leading, spacing: 9) {
                                JournalLabel(chosen.street.panel.rawValue)
                                Text(chosen.kind.title).font(JournalInk.title(28))
                                JournalNote(chosen.condition)
                                if let latest = book.state.collective.projects.last(where: { $0.kind == chosen.kind }) {
                                    Button {
                                        proposal = latest.id
                                        chapter = .proposals
                                    } label: {
                                        Label("Follow the latest proposal", systemImage: "arrow.right.circle")
                                            .font(.callout).foregroundStyle(JournalInk.pine)
                                    }.buttonStyle(.plain)
                                }
                            }
                        }
                        JournalRule()
                        JournalPlaceEntry(book: book, site: chosen, chapter: chapter)
                    }.frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 30).padding(.vertical, 20)
                }.id("\(chosen.id)-\(chapter.rawValue)")
            }
        } else {
            VStack(spacing: 14) {
                Image(systemName: "map").font(.system(size: 30)).foregroundStyle(JournalInk.pine)
                Text("The first project").font(JournalInk.title(26))
                JournalNote("Open Proposals to see the villagers’ ideas. Refresh after the next daylight shift to check for a new site.")
            }.padding(28)
        }
    }
}

private extension PlaceKind {
    var emblem: String {
        switch self {
        case .bench: return "chair.lounge"
        case .tree: return "tree"
        case .garden: return "camera.macro"
        case .library: return "books.vertical"
        case .bakery: return "storefront"
        case .pier: return "fish"
        case .clock: return "clock"
        case .festival: return "sparkles"
        }
    }
}

private extension PlaceRecord {
    var condition: String {
        guard built else { return supplies == 0 ? "Awaiting materials" : "Under construction" }
        return ["In good repair", "Weathered", "Due for care", "Closed for repairs"][wear]
    }
}
