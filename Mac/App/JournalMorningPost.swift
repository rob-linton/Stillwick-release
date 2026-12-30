import SwiftUI

/// These pages share the same saved goal and letter IDs. Browsing another
/// resident never asks the running village for a new snapshot.
struct JournalMorningPost: View {
    let book: JournalBook
    let tab: JournalTab
    let panorama: CGImage?
    let bundle: Bundle
    @Binding var bookmark: JournalBookmark
    let follow: (JournalDestination) -> Void

    private var goals: [Ambition] {
        if tab == .stories {
            return book.morningStories.filter {
                bookmark.resident == nil || $0.owner == bookmark.resident || $0.partner == bookmark.resident
            }
        }
        let all = book.intentions()
        return all.filter { $0.status.active } + all.filter { !$0.status.active }
    }

    var body: some View {
        let office = tab == .post
        let list = goals
        let mail = Array(book.state.post.letters.reversed())
        let chosen = office ? (bookmark.letter ?? mail.first?.id) : (bookmark.goal ?? list.first?.id)
        JournalSplit {
            VStack(alignment: .leading, spacing: 12) {
                if tab == .stories && (!book.state.post.goals.isEmpty || bookmark.resident != nil) { residents }
                JournalPostIndex(book: book, tab: tab, goals: list, letters: mail, selected: chosen) { id in
                    if office {
                        bookmark.letter = id
                    } else {
                        bookmark.goal = id
                        if tab == .ambitions { bookmark.resident = nil }
                    }
                }
            }
        } page: {
            ScrollView {
                VStack(alignment: .leading, spacing: 15) {
                    if office, let letter = mail.first(where: { $0.id == chosen }) {
                        JournalPostOffice(book: book, letter: letter, panorama: panorama, follow: follow)
                    } else if !office, let goal = list.first(where: { $0.id == chosen }) {
                        if tab == .stories {
                            JournalStoryPage(book: book, goal: goal, follow: follow)
                        } else {
                            JournalAmbitionPage(book: book, goal: goal, bundle: bundle, follow: follow)
                        }
                    } else {
                        empty(missing: chosen != nil)
                    }
                }.padding(.horizontal, 30).padding(.vertical, 22)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }.id(chosen)
        }.id(tab)
    }

    private var residents: some View {
        let ids = Set(book.state.post.goals.flatMap { [$0.owner, $0.partner] })
        let names = ids.sorted { (book.name($0), $0) < (book.name($1), $1) }
        return Menu(bookmark.resident.map(book.name) ?? "All residents") {
            Button("All residents") { bookmark.resident = nil; bookmark.goal = nil }
            Divider()
            ForEach(names, id: \.self) { person in
                Button("\(book.name(person))  ·  Resident \(person + 1)") {
                    bookmark.resident = person
                    bookmark.goal = nil
                }
            }
        }.menuStyle(.borderlessButton).padding(.horizontal, 20).padding(.top, 18)
            .foregroundStyle(JournalInk.pine).help("Show stories involving a particular resident")
    }

    @ViewBuilder private func empty(missing: Bool) -> some View {
        JournalLabel("The Morning Post")
        if missing {
            Text("This entry has left the journal").font(JournalInk.title(26))
            JournalNote("The village keeps recent plans and post. Older entries leave the record as new ones arrive.")
            Button("See recent entries") { bookmark = JournalBookmark() }
        } else if tab == .post {
            Text("The first envelope").font(JournalInk.title(26))
            JournalNote("After someone writes a letter, you can follow it from the writing desk to the recipient. Use Refresh to check for new post.")
        } else if let resident = bookmark.resident, tab == .stories {
            Text("No recent stories for \(book.name(resident))").font(JournalInk.title(26))
            Button("See all stories") { bookmark = JournalBookmark() }
        } else {
            Text("A plan starts with a neighbour").font(JournalInk.title(26))
            JournalNote("At seven each morning, a resident can make a new plan. Use Refresh after the village wakes to see the first entry.")
        }
    }
}
