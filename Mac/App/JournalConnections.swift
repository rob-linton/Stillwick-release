import SwiftUI

/// Direction matters. Missing reciprocal ties are not neutral scores.
struct JournalNetwork {
    let actors: [Int], ties: [SocialTie]
    static let capacity = 6

    init(_ relationships: [SocialTie], focus: Int?) {
        let groups = Dictionary(grouping: relationships, by: \.actor)
        actors = groups.keys.sorted { a, b in
            let n = groups[a]!.count, m = groups[b]!.count
            return n == m ? a < b : n > m
        }
        ties = (focus.flatMap { groups[$0] } ?? actors.first.flatMap { groups[$0] } ?? [])
            .sorted { $0.tick == $1.tick ? $0.partner < $1.partner : $0.tick > $1.tick }
    }

    func page(containing partner: Int?) -> Int {
        (ties.firstIndex { $0.partner == partner } ?? 0) / Self.capacity
    }
}

struct JournalConnections: View {
    let book: JournalBook
    let bundle: Bundle
    @Binding var selection: Int?
    @State private var other: Int?

    var body: some View {
        let ties = book.state.social.relationships
        let graph = JournalNetwork(ties, focus: selection)
        if let focus = graph.ties.first(where: { $0.partner == other }) ?? graph.ties.first {
            let reciprocal = ties.contains { $0.actor == focus.partner && $0.partner == focus.actor }
            GeometryReader { bounds in
                HStack(spacing: 0) {
                    VStack(spacing: 0) {
                        controls(graph, focus)
                        JournalRule()
                        let start = graph.page(containing: focus.partner) * JournalNetwork.capacity
                        let contacts = graph.ties.dropFirst(start).prefix(JournalNetwork.capacity)
                        constellation(contacts.map(\.partner), focus)
                    }.frame(width: min(490, bounds.size.width * 0.46))
                    Rectangle().fill(JournalInk.edge).frame(width: 1)
                    JournalTie(book: book, focus: focus, reciprocal: reciprocal) {
                        selection = focus.partner
                        other = focus.actor
                    }.id(PublicDirection(actor: focus.actor, partner: focus.partner))
                }
            }
        } else {
            SocietyEmpty(symbol: "person.3", title: "First impressions",
                         explanation: "As villagers get to know each other, choose a portrait to see how one person feels about another.")
        }
    }

    private struct PublicDirection: Hashable {
        let actor, partner: Int
    }

    private func controls(_ graph: JournalNetwork, _ focus: SocialTie) -> some View {
        let page = graph.page(containing: focus.partner)
        let count = (graph.ties.count + JournalNetwork.capacity - 1) / JournalNetwork.capacity
        return HStack(spacing: 8) {
            JournalLabel("From")
            Picker("Whose perspective?", selection: Binding(get: { focus.actor }, set: { selection = $0; other = nil })) {
                ForEach(graph.actors, id: \.self) { Text(book.socialName($0)).tag($0) }
            }.labelsHidden().frame(maxWidth: 148)
            Spacer(minLength: 0)
            if count > 1 {
                Button {
                    other = graph.ties[(page - 1) * JournalNetwork.capacity].partner
                } label: { Image(systemName: "chevron.left") }
                    .disabled(page == 0).accessibilityLabel("Previous connections")
                Text("\(page + 1) of \(count)").font(.caption).monospacedDigit()
                Button {
                    other = graph.ties[(page + 1) * JournalNetwork.capacity].partner
                } label: { Image(systemName: "chevron.right") }
                    .disabled(page + 1 == count).accessibilityLabel("Next connections")
            } else {
                JournalNote("Select a portrait")
            }
        }.padding(.horizontal, 16).padding(.vertical, 11).background(JournalInk.margin)
    }

    private func constellation(_ ids: [Int], _ focus: SocialTie) -> some View {
        GeometryReader { area in
            let x = area.size.width / 2, y = area.size.height / 2
            let centre = CGPoint(x: ids.count == 1 ? x * 0.6 : x, y: y)
            ZStack {
                ForEach(Array(ids.enumerated()), id: \.element) { i, id in
                    link(i, of: ids.count, id: id, focus: focus, centre: centre, x: x, y: y)
                }
                node(focus.actor, width: min(57, y * 0.43), selected: false).position(centre)
            }
        }
    }

    private func link(_ i: Int, of count: Int, id: Int, focus: SocialTie,
                      centre: CGPoint, x: CGFloat, y: CGFloat) -> some View {
        let angle = CGFloat(i) * 2 * CGFloat.pi / CGFloat(count)
        let point = CGPoint(x: x + (x - 65) * cos(angle), y: y + (y - 43) * sin(angle))
        let selected = id == focus.partner
        return ZStack {
            Path { path in path.move(to: centre); path.addLine(to: point) }
                .stroke(selected ? JournalInk.pine : JournalInk.gold,
                        style: StrokeStyle(lineWidth: selected ? 2.5 : 1.4, dash: selected ? [] : [3,3]))
            Button { other = id } label: {
                node(id, width: min(41, y * 0.30), selected: selected)
            }.buttonStyle(.plain).position(point)
                .accessibilityLabel("How \(book.name(focus.actor)) sees \(book.socialName(id))")
                .accessibilityAddTraits(selected ? .isSelected : [])
        }
    }

    private func node(_ person: Int, width: CGFloat, selected: Bool) -> some View {
        VStack(spacing: 2) {
            if let resident = book.state.lineage.person(person) {
                JournalPortrait(person: resident, day: book.state.lineage.day, bundle: bundle, width: width)
                    .id(person)
            }
            Text(book.socialName(person)).font(.system(size: 13, weight: .semibold))
                .lineLimit(1).minimumScaleFactor(0.8).padding(.horizontal, 8).padding(.vertical, 2)
                .foregroundStyle(selected ? JournalInk.paper : JournalInk.indigo)
                .background(selected ? JournalInk.pine : JournalInk.margin, in: Capsule())
                .frame(maxWidth: 112)
        }.contentShape(Rectangle())
    }
}
