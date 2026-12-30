import Foundation

/// An immutable companion snapshot. The journal never takes the writer's
/// lease, subscribes to the village clock or asks residents to make decisions.
struct JournalBook {
    let state: VillageState
    let people: [Int: Villager]
    let entries: [LifeEvent]   // Newest first, including the owner's unflushed tail.
    let timeline: [JournalEntry]
    let complete: Bool
    let repairs: [TradeFact]

    init(_ state: VillageState, archive: VillageStore.Archive?) {
        self.state = state
        repairs = JournalTrade.repairs(state, archive: archive)
        var index = Dictionary(uniqueKeysWithValues: state.lineage.people.map { ($0.id, $0) })
        var events = Array(state.life.recent.reversed())
        let first = state.lineage.lastEvent - events.count
        do {
            if first > 0 || index.count < state.lineage.nextID {
                guard let archive else { throw JournalReader.Missing.register }
                let reader = JournalReader(archive: archive, village: state.village)
                // A person's archive entry describes the day they arrived.
                // Prefer the live identity for current work and relationships.
                if let last = (0..<state.lineage.nextID).last(where: { index[$0] == nil }) {
                    // Fresh arrivals can already appear on screen while the
                    // owner is still committing their first record.
                    let records: [Villager] = try reader.rows(.people, from: 0, until: last+1)
                    for (key, person) in records.enumerated() {
                        guard person.id == key, person.birth <= state.lineage.day, person.birth >= -36_000,
                              (0...255).contains(person.appearance) else { throw JournalReader.Missing.register }
                        if index[key] == nil { index[key] = person }
                    }
                }
                let past: [LifeEvent] = try reader.rows(.milestones, from: 1, until: first + 1)
                var day = 0
                for (key, event) in past.enumerated() {
                    guard event.id == key + 1, event.day >= day, event.day <= state.lineage.day,
                          index[event.subject] != nil, event.other.map({ index[$0] != nil }) ?? true,
                          event.witnesses.allSatisfy({ index[$0] != nil }) else { throw JournalReader.Missing.register }
                    day = event.day
                }
                events += past.reversed()
            }
            complete = true
        } catch {
            // A busy, unavailable or different register must never replace
            // the owner's good snapshot or appear as an empty family tree.
            index = Dictionary(uniqueKeysWithValues: state.lineage.people.map { ($0.id, $0) })
            complete = false
        }
        people = index
        entries = events
        timeline = JournalEntry.merge(events, state.stories.history)
    }
}

private struct JournalReader {
    enum Missing: Error { case register }
    let archive: VillageStore.Archive
    let village: UUID

    func rows<T: Decodable>(_ table: VillageStore.Archive.Table, from: Int, until: Int) throws -> [T] {
        var result = [T]()
        let decoder = JSONDecoder()
        for start in stride(from: from, to: until, by: 64) {
            try Task.checkCancellation()
            let end = min(until, start + 64)
            let page = try archive.page(table, village: village, ids: start..<end)
            for row in page { result.append(try decoder.decode(T.self, from: row)) }
        }
        return result
    }
}
