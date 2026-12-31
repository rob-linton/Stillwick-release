import SwiftUI

enum JournalChapter: String, CaseIterable {
    case home = "Household", company = "Company", life = "Life & work"
}

struct JournalFamilies: View {
    let book: JournalBook
    @Binding var selection: Int?
    let bundle: Bundle
    @State private var query = ""
    @Binding var chapter: JournalChapter
    let inspect: (Int) -> Void
    let follow: (JournalDestination) -> Void

    private var resident: Villager? {
        selection.flatMap { book.people[$0] } ?? book.state.lineage.person(7) ?? book.state.lineage.people.first
    }

    var body: some View {
        JournalSplit {
            VStack(alignment: .leading, spacing: 12) {
                TextField("Find a resident", text: $query).textFieldStyle(.roundedBorder)
                    .padding(.horizontal, 18).padding(.top, 18)
                ScrollViewReader { list in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 4) {
                            let names = book.people.values.filter {
                                query.isEmpty || $0.name.localizedCaseInsensitiveContains(query)
                            }.sorted { ($0.name, $0.id) < ($1.name, $1.id) }
                            if names.isEmpty { JournalNote("No matching names.") }
                            namesList("In the village", names.filter { book.state.lineage.person($0.id) != nil })
                            namesList("In the archive", names.filter { book.state.lineage.person($0.id) == nil })
                        }.padding(.horizontal, 16).padding(.bottom, 16)
                    }.onChange(of: resident?.id, initial: true) {
                        if let id = resident?.id { list.scrollTo(id, anchor: .center) }
                    }
                }
            }
        } page: {
            if let person = resident {
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        profile(person)
                        Picker("Profile", selection: $chapter) {
                            ForEach(JournalChapter.allCases, id: \.self) { section in
                                Text(section.rawValue).tag(section)
                            }
                        }.pickerStyle(.segmented).labelsHidden()
                        switch chapter {
                        case .home: JournalHousehold(book: book, person: person, follow: focus)
                        case .company: JournalCompany(book: book, person: person, follow: focus, inspect: inspect)
                        case .life: JournalBiography(book: book, person: person, follow: focus)
                        }
                    }.padding(.horizontal, 30).padding(.vertical, 22)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }.id(person.id)
            }
        }
    }

    private func focus(_ id: Int) {
        query = ""
        selection = id
    }

    @ViewBuilder private func namesList(_ title: String, _ people: [Villager]) -> some View {
        if !people.isEmpty {
            JournalLabel(title).padding(.vertical, 7).padding(.leading, 6)
            ForEach(people, id: \.id) { person in
                let chosen = person.id == resident?.id
                Button { selection = person.id } label: {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(person.name).font(.system(size: 14, weight: .semibold))
                        Text(book.role(of: person)).font(.system(size: 12))
                            .foregroundStyle(chosen ? JournalInk.silk : JournalInk.faint)
                    }.padding(.vertical, 7).padding(.horizontal, 10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundStyle(chosen ? JournalInk.paper : JournalInk.indigo)
                        .background(chosen ? JournalInk.indigo : .clear, in: RoundedRectangle(cornerRadius: 7))
                        .contentShape(Rectangle())
                }.buttonStyle(.plain).id(person.id).accessibilityAddTraits(chosen ? .isSelected : [])
            }
        }
    }

    private func profile(_ person: Villager) -> some View {
        let present = book.state.lineage.person(person.id) != nil
        return HStack(spacing: 21) {
            JournalPortrait(person: person, day: present ? book.state.lineage.day : nil, bundle: bundle)
            VStack(alignment: .leading, spacing: 5) {
                JournalLabel("Resident \(person.id + 1)")
                Text(person.name).font(JournalInk.title(37))
                HStack(spacing: 9) {
                    Text(book.role(of: person)).font(JournalInk.prose(16))
                    if let pin = FamilyPin.paint(person.accent) {
                        Image(decorative: pin, scale: 3).help("Family ribbon")
                    }
                }
                Text(book.disposition(of: person)).font(JournalInk.prose(15)).foregroundStyle(JournalInk.pine)
                    .fixedSize(horizontal: false, vertical: true)
                if present, let study = person.studying {
                    JournalNote("Training as a \(study.journalName)  ·  \(person.lessons) of \(Lineage.training) lessons")
                } else if let transfer = book.history(of: person.id).first(where: {
                    $0.kind == .succession && $0.subject == person.id
                }) {
                    JournalNote("Became the village \(transfer.trade?.journalName ?? "shopkeeper") on \(JournalBook.date(transfer.day)).")
                }
                if !book.intentions(of: person.id).isEmpty {
                    JournalJump("Stories with \(person.name)", .involving(person.id), follow)
                }
                let ties = book.encounters(of: person.id)
                if !ties.isEmpty {
                    Menu("Remembered encounters") {
                        ForEach(ties, id: \.id) { tie in
                            Button("\(book.name(tie.id))  ·  \(tie.dates) \(tie.dates == 1 ? "day" : "days")") {
                                focus(tie.id)
                            }
                        }
                    }.menuStyle(.borderlessButton).fixedSize().foregroundStyle(JournalInk.pine)
                        .help("Follow someone \(person.name) has met. Counts use distinct dates in surviving relationships.")
                }
            }
        }
    }
}

struct JournalPortrait: View {
    let person: Villager
    let day: Int?
    let bundle: Bundle
    var width: CGFloat = 101
    @State private var figure: CGImage?

    var body: some View {
        ZStack {
            Ellipse().fill(LinearGradient(colors: [JournalInk.margin, JournalInk.silk],
                                          startPoint: .top, endPoint: .bottom))
            if let figure {
                Image(decorative: figure, scale: 1).resizable().scaledToFit().padding(5)
            } else {
                Text(String(person.name.prefix(1))).font(.custom("Baskerville-SemiBoldItalic", size: width * 0.485))
                    .foregroundStyle(JournalInk.pine)
            }
        }.frame(width: width, height: width * 126 / 101).clipShape(Ellipse())
            .overlay(Ellipse().strokeBorder(JournalInk.gold, lineWidth: 1.5))
            .task(id: day) {
                figure = nil
                guard let day else { return }
                let portrait = await Task.detached(priority: .utility) {
                    JournalArt.portrait(person, day: day, bundle: bundle)
                }.value
                if !Task.isCancelled { figure = portrait }
            }
    }
}
