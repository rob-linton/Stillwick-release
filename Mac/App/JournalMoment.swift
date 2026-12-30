/// Show a visit and its payment together, preserving both facts. A letter
/// needs one link when it first appears, even after earlier entries expire.
struct JournalMoment {
    private let principal: PostRecord
    var tick: Int { principal.tick }
    let facts: [PostRecord]
    let firstMention: Int?
    var emblem: PostStep { principal.step }

    func text(in book: JournalBook, for goal: Ambition) -> String {
        facts.map { book.report($0, goal: goal) }.joined(separator: " ")
    }

    var dateline: String {
        let place = facts.compactMap(\.street).first.map { "  ·  " + $0.panel.rawValue } ?? ""
        return JournalBook.stamp(principal.day, tick) + place
    }

    static func group(_ entries: [PostRecord]) -> [Self] {
        var links = Set<Int>(), groups = [Self]()
        var rest = entries[...]
        while let start = rest.first {
            let facts = Array(rest.prefix { $0.tick == start.tick })
            let linked = facts.compactMap(\.letter).first.flatMap { links.insert($0).inserted ? $0 : nil }
            groups.append(Self(principal: facts.last ?? start, facts: facts, firstMention: linked))
            rest = rest.dropFirst(facts.count)
        }
        return groups
    }
}
