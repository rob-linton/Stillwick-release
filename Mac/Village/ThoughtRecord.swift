/// One admitted decision. Evidence names the time of firsthand memories
/// supplied for this option, never a model-generated account of causality.
struct ThoughtRecord: Codable, Equatable, Sendable {
    let tick: Int
    let actor: Int
    let partner: Int?
    let action: String
    let evidence: [Int]
    let aim: MindAim
    let model: String
    let changed: Bool

    static let limit = 24
    static let memoryLimit = 4
    static let day = 48 * NeighbourShift.midpoint

    func valid(in state: VillageState) -> Bool {
        // Earlier participants and memories may since have left the live
        // cohort or been forgotten. IDs are never reused by replacements.
        func known(_ id: Int) -> Bool { id >= 0 && id < state.lineage.nextID }
        guard tick > 0, tick <= state.elapsed, tick.isMultiple(of: NeighbourShift.midpoint), known(actor),
              partner.map({ known($0) && $0 != actor }) ?? true,
              evidence.count <= Self.memoryLimit, Set(evidence).count == evidence.count,
              evidence.allSatisfy({ $0 > 0 && $0 <= tick && $0.isMultiple(of: NeighbourShift.midpoint) }),
              LanguageReading.models.contains(model),
              (1...120).contains(action.utf8.count)
        else { return false }
        let date = VillageDate(ticks: tick)
        guard date.minute == 30 else { return false }
        if tick / NeighbourShift.midpoint == state.neighbourhood.revision {
            guard let mind = state.minds.mind(actor),
                  partner.map({ state.lineage.person($0) != nil }) ?? true,
                  evidence.allSatisfy({ mark in mind.memories.contains {
                      $0.tick == mark && matches($0, in: state)
                  } }) else { return false }
        }
        return describesAction(in: state.lineage) { _ in true }
    }

    /// Several experiences can settle at the same tick. A journal may
    /// describe a specific memory only if a single eligible one remains.
    func matches(_ memory: MindMemory, in state: VillageState) -> Bool {
        guard evidence.contains(memory.tick), memory.tick <= tick,
              state.minds.mind(actor)?.memories.contains(memory) == true else { return false }
        if let id = memory.site {
            guard let site = state.places.sites.first(where: { $0.id == id }) else { return false }
            return VillageDate(ticks: tick).hour == 5 && action.hasSuffix(site.kind.title.lowercased())
        }
        guard memory.kind == .shortage else { return partner != nil && memory.other == partner }
        return describesAction(in: state.lineage) { proposal in
            switch proposal {
            case .place(let kind): return kind == .pier || kind == .bakery
            case .morning(let kind): return kind.price > 0
            case .neighbours(let kind): return kind.transfers
            case .lunch: return partner == nil
            case .tea: return false
            }
        }
    }

    private func describesAction(in line: Lineage, where eligible: (ThoughtAction) -> Bool) -> Bool {
        let possible = ThoughtAction.candidates(hour: VillageDate(ticks: tick).hour).filter(eligible)
        let others: [String?] = partner.map { names($0, in: line) } ?? [nil]
        return names(actor, in: line).contains { person in
            others.contains { other in possible.contains { $0.text(person, other) == action } }
        }
    }

    // A departed resident can have either appearance-based name for
    // this ID. Include the ID suffix only if the menu had a namesake.
    private func names(_ id: Int, in line: Lineage) -> [String] {
        let names = line.person(id).map { [$0.name] } ??
            [Villager.name(id: id, appearance: 0), Villager.name(id: id, appearance: 1)]
        guard action.contains("(\(id))") else { return names }
        return names.map { "\($0) (\(id))" }
    }

    static func latest(for actor: Int, previous: [Self], in state: VillageState) -> Self? {
        guard let last = previous.suffix(limit).last(where: { $0.actor == actor }),
              last.valid(in: state), state.elapsed - last.tick < 7 * day,
              last.tick / NeighbourShift.midpoint < state.elapsed / NeighbourShift.midpoint
        else { return nil }
        return last
    }
}
