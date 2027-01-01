/// A bulletin, public work, several council minutes and a personal
/// agreement can share a tick. Keep their identities separate.
struct JournalLiveLine: Identifiable, Equatable {
    let tick: Int
    let category: BulletinKind?
    let date, heading, text: String

    private let slot: Int
    var id: Int { tick * (3 * Bulletin.limit + 3) + slot }

    init(_ entry: Bulletin) {
        slot = 0
        tick = entry.tick
        category = entry.kind
        date = JournalBook.date(entry.day)
        heading = entry.kind.title + (entry.street.map { "   ·   " + $0.rawValue.capitalized } ?? "")
        text = entry.text
    }

    private init(_ at: Int, heading: String, text: String, project: Bool = false, position: Int? = nil) {
        slot = position ?? (project ? 1 : Bulletin.limit + 2)
        tick = at
        category = project ? .place : nil
        date = "Watched day \(VillageDate(ticks: tick).day)"
        self.heading = heading
        self.text = text
    }

    private init(_ event: CouncilEvent, ordinal: Int) {
        tick = event.tick
        slot = 2 + ordinal
        category = .social
        date = "Watched day \(VillageDate(ticks: tick).day)"
        heading = "Council   ·   " + event.source
        text = event.headline
    }

    static func reflections(_ state: VillageState) -> [Self] {
        // A recorded change takes the place of its intention. Multiple
        // calendar updates in one tick share a single entry.
        var rows = [Int: Self]()
        for event in state.social.learning.history.suffix(Bulletin.limit) {
            if let person = state.lineage.person(event.actor) {
                rows[event.tick] = Self(event.tick, heading: "Character   ·   " + event.quality.title,
                                        text: event.lesson(for: person.name))
            }
        }
        var projects = [Int: Self]()
        for event in state.collective.events.suffix(Bulletin.limit) {
            projects[event.tick] = Self(event.tick, heading: "Proposal   ·   " + event.source,
                                        text: event.headline, project: true)
        }
        let minutes = state.council.events.suffix(Bulletin.limit)
        var council = [Self]()
        var ordinal = 0
        for event in minutes {
            ordinal = council.last?.tick == event.tick ? ordinal + 1 : 0
            council.append(Self(event, ordinal: ordinal))
        }
        for record in state.reflections.suffix(Bulletin.limit) {
            if record.kind == .civic && projects[record.tick] != nil { continue }
            if record.kind == .council && minutes.contains(where: {
                $0.tick == record.tick && $0.choice != nil && $0.actor.id == record.actor
            }) { continue }
            if let text = record.text(in: state.lineage) {
                let heading = "Reflection   ·   " + record.kind.title + "   ·   " + record.model
                rows[record.tick] = Self(record.tick, heading: heading, text: text)
            }
        }
        for turn in state.social.turns.suffix(Bulletin.limit) {
            if let text = turn.decisionText(in: state.lineage) {
                rows[turn.tick] = Self(turn.tick, heading: "Negotiation", text: text)
            }
        }
        for event in state.social.events.suffix(Bulletin.limit) {
            if let item = Self(event, in: state.lineage) { rows[event.tick] = item }
        }
        // Show one explanation per change. Keep the public decision if
        // it shares this instant. Civic views retains the full sequence.
        for change in (state.council.outlook?.changes ?? []).suffix(Bulletin.limit)
            where rows[change.tick] == nil && !minutes.contains(where: { $0.tick == change.tick }) {
            rows[change.tick] = Self(change.tick, heading: "Civic views   ·   " + change.origin,
                                     text: change.text + "  ·  \(change.before) → \(change.after)")
        }
        var changes = Array(rows.values) + projects.values + council
        var previous: Int?
        for note in (state.council.research?.events ?? []).suffix(Bulletin.limit) {
            ordinal = previous == note.tick ? ordinal + 1 : 0
            previous = note.tick
            changes.append(Self(note.tick, heading: "Research   ·   " + note.title, text: note.text,
                                position: Bulletin.limit + 3 + ordinal))
        }
        previous = nil
        for event in (state.council.inquiries?.events ?? []).suffix(Bulletin.limit) {
            ordinal = previous == event.tick ? ordinal + 1 : 0
            previous = event.tick
            changes.append(Self(event.tick, heading: "Inquiry #\(event.id)   ·   " + event.kind.title, text: event.summary,
                                position: 2 * Bulletin.limit + 3 + ordinal))
        }
        return Array(changes.sorted { $0.id < $1.id }.suffix(Bulletin.limit))
    }

    private init?(_ event: CommitmentEvent, in line: Lineage) {
        guard let description = event.shortSummary(in: line) else { return nil }
        self.init(event.tick, heading: "Commitment   ·   " + event.status.label, text: description)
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
        return visible.last != held.entries.last || reflections != held.reflections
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
