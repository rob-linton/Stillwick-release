import SwiftUI

/// Keep the retained public turns between two permanent identities together.
/// Missing lines stay missing. A model decision is never quoted as speech.
struct PublicExchange: Identifiable {
    struct Pair: Hashable {
        let a, b: Int
        init(_ a: Int, _ b: Int) { self.a = min(a, b); self.b = max(a, b) }
    }

    struct Turn {
        let actor, tick: Int
        let words, model: String
    }

    let id: Pair
    var turns: [Turn]

    static func recent(in state: VillageState) -> [Self] {
        var pairs = [Pair: [Turn]]()
        for item in state.reflections {
            guard item.kind.isConversation, let other = item.partner, let line = item.line else { continue }
            pairs[Pair(item.actor, other), default: []].append(
                Turn(actor: item.actor, tick: item.tick, words: line, model: item.model))
        }
        return pairs.map { Self(id: $0.key, turns: $0.value) }
            .sorted { $0.turns.last!.tick > $1.turns.last!.tick }
    }

    func outcome(in state: VillageState) -> SocialCommitment? {
        for turn in turns.reversed() {
            let agreement = state.reflections.last { $0.tick == turn.tick }?.agreement
            if let match = state.social.commitments.last(where: {
                $0.id == agreement || $0.id == turn.tick || $0.agreement == turn.tick ||
                    ($0.status == .declined && $0.updated == turn.tick && Pair($0.actor, $0.partner) == id)
            }) { return match }
        }
        return nil
    }
}

struct JournalConversationPage: View {
    let book: JournalBook
    let bundle: Bundle
    @State private var pair: PublicExchange.Pair?

    var body: some View {
        let exchanges = PublicExchange.recent(in: book.state)
        if let current = exchanges.first(where: { $0.id == pair }) ?? exchanges.first {
            JournalSplit {
                ScrollView {
                    VStack(alignment: .leading, spacing: 5) {
                        JournalLabel("Recent exchanges").padding(.leading, 10).padding(.bottom, 6)
                        ForEach(exchanges) { item in
                            let count = item.turns.count == 1 ? "1 turn" : "\(item.turns.count) turns"
                            SocietyIndexRow(title: title(item), detail: count + "  ·  " + item.turns.last!.model,
                                            selected: current.id == item.id) { pair = item.id }
                        }
                    }.padding(14)
                }
            } page: {
                transcript(current)
            }
        } else {
            SocietyEmpty(symbol: "bubble.left.and.bubble.right", title: "Between neighbours",
                         explanation: "This is where you’ll find the villagers’ own words. Refresh after a local model has generated a conversation.")
        }
    }

    private func title(_ item: PublicExchange) -> String {
        book.socialName(item.id.a) + " & " + book.socialName(item.id.b)
    }

    private func transcript(_ item: PublicExchange) -> some View {
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text(title(item)).font(JournalInk.title(26))
                Spacer()
                if let outcome = item.outcome(in: book.state) {
                    JournalLabel(outcome.activity.promiseTitle + "  ·  " + outcome.status.label, JournalInk.pine)
                }
            }.padding(.horizontal, 24).padding(.vertical, 12)
            JournalRule()
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 17) {
                    ForEach(item.turns, id: \.tick) { turn in
                        HStack(alignment: .top, spacing: 14) {
                            if let person = book.state.lineage.person(turn.actor) {
                                JournalPortrait(person: person, day: book.state.lineage.day, bundle: bundle, width: 48)
                                    .id(person.id)
                            }
                            VStack(alignment: .leading, spacing: 6) {
                                HStack(spacing: 8) {
                                    JournalLabel(book.socialName(turn.actor),
                                                 turn.actor == item.id.a ? JournalInk.lacquer : JournalInk.pine)
                                    Text("·  " + turn.model).font(.caption).foregroundStyle(JournalInk.faint)
                                    Spacer()
                                    Text(JournalBook.watched(turn.tick)).font(.caption).monospacedDigit()
                                        .foregroundStyle(JournalInk.faint)
                                }
                                Text(verbatim: "“\(turn.words)”").font(JournalInk.prose(17))
                                    .fixedSize(horizontal: false, vertical: true)
                                    .lineSpacing(3).textSelection(.enabled)
                            }
                        }.accessibilityElement(children: .combine)
                    }
                }.padding(.horizontal, 24).padding(.vertical, 17)
            }.defaultScrollAnchor(.bottom, for: .initialOffset).id(item.id)
        }
    }
}
