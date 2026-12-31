/// A reflection can arrive in the middle of a shift, including alongside
/// a bulletin. Keep both without changing the settlement ledger.
struct JournalLiveLine: Identifiable, Equatable {
    let tick: Int
    let category: BulletinKind?
    let date, heading, text: String

    var id: Int { tick * 2 + (category == nil ? 1 : 0) }

    init(_ entry: Bulletin) {
        tick = entry.tick
        category = entry.kind
        date = JournalBook.date(entry.day)
        heading = entry.kind.title + (entry.street.map { "   ·   " + $0.rawValue.capitalized } ?? "")
        text = entry.text
    }

    private init?(_ record: CognitionRecord, in line: Lineage) {
        guard let description = record.text(in: line) else { return nil }
        tick = record.tick
        category = nil
        date = "Watched day \(VillageDate(ticks: tick).day)"
        heading = "Reflection   ·   " + record.kind.title + "   ·   " + record.model
        text = description
    }

    static func reflections(_ state: VillageState) -> [Self] {
        state.reflections.suffix(Bulletin.limit).compactMap { Self($0, in: state.lineage) }
    }
}

/// Keep both visible tails fixed while reading. Their owner callbacks are
/// independent, so an incoming bulletin cannot erase a pending reflection.
struct JournalLiveHistory {
    private(set) var visible: [Bulletin]
    private(set) var reflections: [JournalLiveLine]
    private var held: (entries: [Bulletin], reflections: [JournalLiveLine])?
    var following: Bool { held == nil }
    var waiting: Bool {
        guard let held else { return false }
        return visible.last != held.entries.last || reflections.last != held.reflections.last
    }

    var lines: [JournalLiveLine] {
        (visible.map(JournalLiveLine.init) + reflections).sorted { $0.id < $1.id }
    }

    init(_ entries: [Bulletin], reflections: [JournalLiveLine] = []) {
        visible = entries
        self.reflections = reflections
    }

    mutating func receive(_ entries: [Bulletin]) {
        if following { visible = entries } else { held?.entries = entries }
    }

    mutating func receive(reflections lines: [JournalLiveLine]) {
        if following { reflections = lines } else { held?.reflections = lines }
    }

    mutating func hold() {
        if following { held = (visible, reflections) }
    }

    mutating func follow() {
        if let held { (visible, reflections) = held }
        held = nil
    }
}
