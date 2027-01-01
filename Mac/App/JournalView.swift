import SwiftUI

struct JournalView: View {
    let book: JournalBook
    let panorama: CGImage?
    let aiEnabled: Bool
    let refresh: () -> Void
    var connect: JournalConnection = { _ in }
    var bundle: Bundle = .main
    var sample: AIPerformance?
    @State var tab: JournalTab = .chronicle
    @State var selection: Int?
    @State var filter = JournalFilter.all
    @State var chapter = JournalChapter.home
    @State var lens = JournalMindLens.outlook
    @State var society = SocietySection.conversations
    @State var places = JournalPlacesPage.Chapter.places
    @State var proposal: Int?
    @State var community = JournalCommunityBookmark()
    @State var study = JournalStudyBookmark()
    @State var bookmark = JournalBookmark()
    @State private var quarter: Int?
    @State private var encounter: Int?
    @State private var liveDay: Int?
    @State private var livePicture: CGImage?
    private var day: Int { (tab == .live ? liveDay : nil) ?? book.state.lineage.day }
    private var season: VillageSeason { VillageSeason(day: day) }

    var body: some View {
        VStack(spacing: 0) {
            masthead
            JournalNavigation(tab: $tab, refresh: refresh)
            JournalRule()
            if !book.complete {
                Text("The archive is unavailable. Showing current residents and recent events only.")
                    .font(.callout).padding(8).foregroundStyle(JournalInk.lacquer)
            }
            switch tab {
            case .live:
                JournalLivePage(book: book, connect: connect, day: $liveDay)
            case .places:
                JournalPlacesPage(book: book, bundle: bundle, chapter: $places, proposal: $proposal)
            case .chronicle:
                JournalChronicle(book: book, quarter: $quarter, filter: $filter, inspect: inspect) { id in
                    selection = id
                    chapter = .home
                    tab = .families
                }
            case .families:
                JournalFamilies(book: book, selection: $selection, bundle: bundle, chapter: $chapter,
                                inspect: inspect, follow: follow)
            case .stories, .ambitions, .post:
                JournalMorningPost(book: book, tab: tab, panorama: panorama, bundle: bundle,
                                   bookmark: $bookmark, follow: follow)
            case .trade:
                JournalMarket(book: book)
            case .mind:
                JournalMind(book: book, bundle: bundle, selection: $selection, lens: $lens)
            case .society:
                JournalSociety(book: book, bundle: bundle, page: $society, selection: $selection,
                               sample: sample, showCouncil: { tick in
                    community.trace(tick)
                    tab = .community
                }) { id in
                    proposal = id
                    places = .proposals
                    tab = .places
                }
            case .community:
                JournalCommunity(book: book, bundle: bundle, bookmark: $community) { id in
                    selection = id
                    chapter = .home
                    tab = .families
                }
            case .research:
                JournalStudy(book: book, bundle: bundle, aiEnabled: aiEnabled, selection: $study,
                             encounter: $encounter, follow: follow) { policy in
                    community.follow(policy, archive: true)
                    tab = .community
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .foregroundStyle(JournalInk.indigo)
        .background(JournalInk.paper)
        .tint(JournalInk.pine)
        .environment(\.colorScheme, .light)
    }

    private func follow(_ destination: JournalDestination) {
        if case .resident(let id) = destination {
            selection = id
            chapter = .home
        }
        tab = bookmark.follow(destination)
    }

    private func inspect(_ id: Int) {
        encounter = id
        study.page = .notes
        tab = .research
    }

    private var masthead: some View {
        ZStack(alignment: .leading) {
            JournalInk.indigo
            if let panorama = (season == book.state.season ? nil : livePicture) ?? panorama {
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
                    Image(systemName: season.emblem)
                        .font(.system(size: 14, weight: .medium)).foregroundStyle(JournalInk.silk)
                }
                Text("Village Journal").font(.custom("Baskerville-SemiBoldItalic", size: 47))
                    .foregroundStyle(JournalInk.paper)
                Text(JournalBook.date(day)).font(JournalInk.prose(17)).foregroundStyle(JournalInk.silk)
            }.padding(.leading, 32)
        }.frame(height: 158).clipped().overlay(alignment: .bottom) {
            Rectangle().fill(JournalInk.gold).frame(height: 2)
        }.task(id: season) {
            guard season != book.state.season else { livePicture = nil; return }
            let art = await Task.detached(priority: .utility) { [season, bundle] in
                JournalArt.panorama(season, bundle: bundle)
            }.value
            if !Task.isCancelled { livePicture = art }
        }
    }

}
