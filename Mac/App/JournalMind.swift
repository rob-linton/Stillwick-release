import SwiftUI

enum JournalMindLens: String, CaseIterable {
    case outlook = "Outlook", plans = "Plans", reflections = "Reflections"
    case beliefs = "Beliefs", memories = "Memories", character = "Character"
}

/// Each page is a view of one saved mind. Share the selection with
/// Families, but never carry a departed resident's mind to a successor.
struct JournalMind: View {
    let book: JournalBook
    let bundle: Bundle
    @Binding var selection: Int?
    @Binding var lens: JournalMindLens
    @State private var query = ""

    private var people: [Villager] {
        book.state.lineage.people.sorted { ($0.name, $0.id) < ($1.name, $1.id) }
    }

    private var focus: Villager? {
        if let selection, let person = book.state.lineage.person(selection) { return person }
        let plans = book.state.thoughts.last { book.state.lineage.person($0.actor) != nil }
        let reflections = book.state.reflections.last { book.reflectionText($0) != nil }
        let preferred = lens == .reflections ? reflections?.actor : plans?.actor
        if let author = preferred ?? reflections?.actor ?? plans?.actor {
            return book.state.lineage.person(author)
        }
        if let latest = book.state.minds.changes.last, let person = book.state.lineage.person(latest.person) {
            return person
        }
        return people.first
    }

    var body: some View {
        let person = focus
        JournalSplit {
            index(selected: person?.id)
        } page: {
            if let person, let mind = book.state.minds.mind(person.id) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        profile(person, mind)
                        Picker("Explore this mind", selection: $lens) {
                            ForEach(JournalMindLens.allCases, id: \.self) { item in
                                Text(item.rawValue).tag(item)
                            }
                        }.pickerStyle(.segmented).labelsHidden()
                        switch lens {
                        case .outlook: JournalMindOutlook(book: book, mind: mind)
                        case .plans: JournalMindPlans(book: book, mind: mind)
                        case .reflections: JournalMindReflections(book: book, mind: mind)
                        case .beliefs: JournalMindBeliefs(book: book, mind: mind, follow: choose)
                        case .memories: JournalMindMemories(book: book, mind: mind)
                        case .character: JournalMindCharacter(book: book, mind: mind)
                        }
                    }.padding(.horizontal, 28).padding(.vertical, 20)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }.id(person.id)
            } else {
                JournalNote("No resident has a current profile.").padding(24)
            }
        }
    }

    private func choose(_ id: Int) {
        query = ""
        selection = id
    }

    private func index(selected: Int?) -> some View {
        let authors = Set(book.state.thoughts.map(\.actor))
        let thinkers = Set(book.state.reflections.compactMap { book.reflectionText($0) == nil ? nil : $0.actor })
        let matches = people.filter { query.isEmpty || $0.name.localizedCaseInsensitiveContains(query) }
        return VStack(alignment: .leading, spacing: 12) {
            TextField("Find a resident", text: $query).textFieldStyle(.roundedBorder)
                .padding(.horizontal, 18).padding(.top, 18)
            ScrollViewReader { list in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 4) {
                        JournalLabel("In the village  ·  \(matches.count)").padding(.vertical, 6).padding(.leading, 6)
                        if matches.isEmpty { JournalNote("No matching names.") }
                        ForEach(matches, id: \.id) { person in
                            let active = selected == person.id
                            Button { selection = person.id } label: {
                                HStack(spacing: 10) {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(person.name).font(.system(size: 14, weight: .semibold))
                                        Text(book.role(of: person)).font(.system(size: 12))
                                            .foregroundStyle(active ? JournalInk.silk : JournalInk.faint)
                                    }
                                    Spacer(minLength: 0)
                                    if thinkers.contains(person.id) {
                                        Image(systemName: "brain").font(.caption)
                                            .foregroundStyle(active ? JournalInk.silk : JournalInk.pine)
                                            .accessibilityLabel("Has a local reflection")
                                            .help("See Reflections for this resident")
                                    }
                                    if authors.contains(person.id) {
                                        Image(systemName: "bookmark.fill").font(.caption)
                                            .foregroundStyle(active ? JournalInk.silk : JournalInk.lacquer)
                                            .accessibilityLabel("Has a local plan")
                                            .help("See Plans for this resident")
                                    }
                                    if active {
                                        Image(systemName: "chevron.right").font(.caption.bold())
                                            .foregroundStyle(JournalInk.silk).accessibilityHidden(true)
                                    }
                                }.padding(.vertical, 7).padding(.horizontal, 10)
                                    .foregroundStyle(active ? JournalInk.paper : JournalInk.indigo)
                                    .background(active ? JournalInk.indigo : .clear, in: RoundedRectangle(cornerRadius: 7))
                                    .contentShape(Rectangle())
                            }.buttonStyle(.plain).id(person.id).accessibilityAddTraits(active ? .isSelected : [])
                        }
                    }.padding(.horizontal, 16).padding(.bottom, 16)
                }.onChange(of: selected, initial: true) {
                    if let selected { list.scrollTo(selected, anchor: .top) }
                }
            }
        }
    }

    private func profile(_ person: Villager, _ mind: ResidentMind) -> some View {
        HStack(spacing: 20) {
            JournalPortrait(person: person, day: book.state.lineage.day, bundle: bundle)
            VStack(alignment: .leading, spacing: 5) {
                JournalLabel("Resident \(person.id + 1)  ·  \(book.role(of: person))")
                Text(person.name).font(JournalInk.title(36))
                Text(book.disposition(of: person)).font(JournalInk.prose(15)).foregroundStyle(JournalInk.pine)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 7) {
                    Image(systemName: "moon.stars").foregroundStyle(JournalInk.lacquer).accessibilityHidden(true)
                    Text(mind.reflections == 1 ? "1 night of reflection" : "\(mind.reflections) nights of reflection")
                    Text("·")
                    Text(mind.memories.count == 1 ? "1 memory" : "\(mind.memories.count) memories")
                }.font(.system(size: 13, weight: .medium)).foregroundStyle(JournalInk.faint).padding(.top, 3)
            }
        }
    }
}
