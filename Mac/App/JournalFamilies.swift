import SwiftUI

struct JournalFamilies: View {
    let book: JournalBook
    @Binding var selection: Int?
    let bundle: Bundle
    @State private var query = ""

    private var resident: Villager? {
        selection.flatMap { book.people[$0] } ?? book.people[7] ?? book.state.lineage.people.first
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
                        let links = book.links(person)
                        if !links.isEmpty {
                            JournalRule()
                            JournalLabel("Family & teachers")
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 152), alignment: .leading)],
                                      alignment: .leading, spacing: 10) {
                                ForEach(links.indices, id: \.self) { index in
                                    let entry = links[index]
                                    Button { focus(entry.id) } label: {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(entry.label).font(.system(size: 12)).foregroundStyle(JournalInk.faint)
                                            HStack {
                                                Text(book.name(entry.id)).font(JournalInk.title(19))
                                                Image(systemName: "arrow.up.right").font(.system(size: 11))
                                            }.foregroundStyle(JournalInk.pine)
                                        }.contentShape(Rectangle())
                                    }.buttonStyle(.plain)
                                }
                            }
                        }
                        JournalRule()
                        JournalLabel("Life & gatherings")
                        JournalEvents(book: book, events: book.history(of: person.id), follow: focus)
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
                Text(book.role(of: person)).font(JournalInk.prose(16))
                if present, let study = person.studying {
                    JournalNote("Training as a \(study.journalName)  ·  \(person.lessons) of \(Lineage.training) lessons")
                } else if let transfer = book.history(of: person.id).first(where: {
                    $0.kind == .succession && $0.subject == person.id
                }) {
                    JournalNote("Became the village \(transfer.trade?.journalName ?? "shopkeeper") on \(JournalBook.date(transfer.day)).")
                } else if present {
                    JournalNote("Household \(person.home + 1)")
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

private struct JournalPortrait: View {
    let person: Villager
    let day: Int?
    let bundle: Bundle
    @State private var figure: CGImage?

    var body: some View {
        ZStack {
            Ellipse().fill(LinearGradient(colors: [JournalInk.margin, JournalInk.silk],
                                          startPoint: .top, endPoint: .bottom))
            if let figure {
                Image(decorative: figure, scale: 1).resizable().scaledToFit().padding(5)
            } else {
                Text(String(person.name.prefix(1))).font(.custom("Baskerville-SemiBoldItalic", size: 49))
                    .foregroundStyle(JournalInk.pine)
            }
        }.frame(width: 101, height: 126).clipShape(Ellipse())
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
