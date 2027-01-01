extension ResearchLedger {
    func valid(in state: VillageState) -> Bool {
        let c = state.council, mode = c.mode
        func known(_ person: PlacePerson) -> Bool {
            (0..<state.lineage.nextID).contains(person.id) && (0..<256).contains(person.look) &&
                state.lineage.person(person.id).map { $0.appearance == person.look } != false
        }
        func dated(_ dates: [Int]) -> Bool {
            dates.allSatisfy { $0 > 0 && $0 <= state.elapsed } &&
                zip(dates, dates.dropFirst()).allSatisfy { $0 <= $1 }
        }
        guard mode.usesResearch, people.count <= 64, judgements.count <= 48, estimates.count <= 64,
              lessons.count <= 256, comparisons.count <= 24, errors.count <= 48, events.count <= 24,
              mode.usesReflection || (people.isEmpty && judgements.isEmpty && estimates.isEmpty && term == nil),
              mode.usesArchive || lessons.isEmpty, mode.usesAlternatives || comparisons.isEmpty,
              term == nil || term == c.term?.id,
              Set(lessons.map(\.id)).count == lessons.count,
              Set(comparisons.map(\.tick)).count == comparisons.count,
              Set(people.map(\.resident.id)).count == people.count,
              Set(estimates.map(\.resident.id)).count == estimates.count,
              people.allSatisfy({ known($0.resident) && state.lineage.person($0.resident.id) != nil &&
                  (0...1_000_000_000).contains($0.attempts) && (0...$0.attempts).contains($0.correct) &&
                  (10...95).contains($0.confidence) }),
              estimates.allSatisfy({ known($0.resident) && (10...95).contains($0.confidence) && term != nil }),
              dated(judgements.map(\.tick)), judgements.allSatisfy({ known($0.resident) &&
                  (10...95).contains($0.before) && (10...95).contains($0.after) }) else { return false }
        guard dated(lessons.map(\.tick)), lessons.allSatisfy({ known($0.sponsor) && $0.id > 0 && $0.id < c.next &&
                  (0...1152).contains($0.closed) && (0...30).contains($0.jobs) &&
                  (0...192).contains($0.shortages) && (0...6).contains($0.transfers) }),
              dated(events.map(\.tick)), events.allSatisfy({ !$0.title.isEmpty && !$0.text.isEmpty &&
                  $0.title.utf8.count <= 32 && $0.text.utf8.count <= 120 }),
              dated(errors.map(\.tick)), errors.allSatisfy({ [3,7,14,30].contains($0.days) &&
                  (-11520...11520).contains($0.closed) && (-1440...1440).contains($0.jobs) }),
              dated(comparisons.map(\.tick)), comparisons.allSatisfy({ $0.valid(at: state.elapsed) }) else { return false }
        return true
    }
}
