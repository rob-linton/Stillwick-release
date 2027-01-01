extension InquiryLedger {
    func valid(in council: VillageCouncil, state: VillageState) -> Bool {
        let line = state.lineage, now = state.elapsed
        func known(_ p: PlacePerson) -> Bool {
            (0..<line.nextID).contains(p.id) && (0...255).contains(p.look) &&
                line.person(p.id).map { $0.appearance == p.look } != false
        }
        guard council.mode.usesInquiries || council.mode.usesExpertise,
              council.mode.usesExpertise || (expertise.isEmpty && lastReview == nil),
              lastReview.map({ $0 > 0 && $0 <= now }) != false,
              expertise.count <= 24, Set(expertise.map { $0.person.id }).count == expertise.count,
              expertise.allSatisfy({ known($0.person) && line.person($0.person.id) != nil && $0.valid }),
              council.mode.usesInquiries || (active == nil && closed.isEmpty && events.isEmpty),
              closed.count <= 10, events.count <= 32,
              zip(events, events.dropFirst()).allSatisfy({ $0.tick < $1.tick && $0.id <= $1.id }) else { return false }
        var lastID = 0, lastTick = 0
        for item in closed + (active.map { [$0] } ?? []) {
            guard item.consistent, item.id > lastID, item.id < council.next, item.opened > lastTick,
                  item.updated >= item.opened, item.updated <= now, item.subject.remedy == item.policy,
                  known(item.reporter), item.investigator.map(known) != false, item.witness.map(known) != false,
                  item.reporter != item.investigator, item.witness == nil || item.witness != item.investigator,
                  (1...5).contains(item.sources), (0...2).contains(item.repeated),
                  (item.subject.threshold...100_000).contains(item.before),
                  (0...100_000).contains(item.after ?? 0),
                  (item.finding?.utf8.count ?? 0) <= 384, (item.result?.utf8.count ?? 0) <= 384,
                  item.phase == .petition || item.phase == .dismissed || item.investigator != nil,
                  item.phase != .collecting || item.extended,
                  item.law.map({ $0 > item.id && $0 < council.next }) != false else { return false }
            if let archived = item.archived {
                guard item != active, archived == item.updated, item.result != nil,
                      item.phase == .dismissed || item.phase == .teaching else { return false }
            } else if item != active || item.phase == .dismissed { return false }
            lastID = item.id
            lastTick = item.updated
        }
        if let active {
            guard let last = events.last, last.id == active.id, last.tick <= active.updated,
                  last.policy == active.policy else { return false }
            let expected: InquiryEvent.Kind
            switch active.phase {
            case .petition, .collecting: expected = .request
            case .commissioned: expected = .opening
            case .inspected: expected = .inspection
            case .researched: expected = .archive
            case .assessed: expected = .assessment
            case .recommended: expected = .finding
            case .listed, .voting, .trial: expected = .correction
            case .teaching: expected = active.law == nil ? .finding : .outcome
            case .dismissed: return false
            }
            guard last.kind == expected else { return false }
        }
        for row in events {
            if let file = active?.id == row.id ? active : closed.first(where: { $0.id == row.id }) {
                guard row.policy == file.policy, row.subject == file.subject,
                      row.tick >= file.opened && row.tick <= file.updated,
                      row.kind != .finding || (row.actor == file.investigator && row.note == file.finding &&
                          row.before == file.before && row.after == file.after) else { return false }
            }
            guard row.id > 0, row.id <= lastID, row.tick > 0, row.tick <= lastTick,
                  row.subject.remedy == row.policy, known(row.actor), row.actor != row.peer,
                  row.peer.map(known) != false, row.note.utf8.count <= 384, !row.note.isEmpty,
                  (row.before != nil) == (row.kind == .finding), (row.after != nil) == (row.kind == .finding),
                  (0...100_000).contains(row.before ?? 0), (0...100_000).contains(row.after ?? 0),
                  row.street == nil || row.kind == .inspection,
                  row.source == "Village" || row.source == "Neighbours" || LanguageReading.models.contains(row.source)
            else { return false }
        }
        return true
    }
}

extension PublicInquiry {
    /// Validate the chain of decisions, including a finding made while
    /// its proposed trial is still waiting for a sponsor.
    fileprivate var consistent: Bool {
        guard extended == false || after != nil,
              result == nil || phase == .teaching || phase == .dismissed,
              succeeded == nil || (phase == .teaching && law != nil),
              law == nil || finding != nil,
              finding == nil || after != nil,
              witness == nil || (witness != reporter && witness != investigator)
        else { return false }
        switch phase {
        case .petition:
            return investigator == nil && updated == opened && witness == nil && after == nil && sources == 1
        case .commissioned:
            return witness == nil && after == nil && sources == 1
        case .inspected, .researched:
            return after == nil && sources >= 2
        case .assessed, .collecting:
            return after != nil && sources >= 3 && witness != nil && finding == nil
        case .recommended, .listed:
            return finding != nil && law == nil
        case .voting, .trial:
            return law != nil
        case .teaching:
            return result != nil && finding != nil
        case .dismissed:
            return result != nil
        }
    }
}
