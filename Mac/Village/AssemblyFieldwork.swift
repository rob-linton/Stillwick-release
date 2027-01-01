/// Bind a demonstration to its public record, including the two dated
/// figures on a finding. A later vote cannot alter a chart in transit.
struct AssemblyFieldwork: Codable, Equatable {
    enum Kind: String, Codable, CaseIterable {
        case opening, inspection, archive, assessment, finding, correction, lesson

        var occasion: AssemblyCall.Occasion {
            switch self {
            case .lesson: return .petition
            case .correction: return .notice
            default: return .council
            }
        }
    }

    let id: Int
    let kind: Kind
    let subject: InquirySubject
    let before, after: Int?

    init?(_ event: InquiryEvent) {
        guard let kind = Kind(rawValue: event.kind.rawValue) else { return nil }
        if kind == .lesson && event.peer == nil { return nil }
        id = event.id
        self.kind = kind
        subject = event.subject
        before = kind == .finding ? event.before : nil
        after = kind == .finding ? event.after : nil
        if kind == .finding && (before == nil || after == nil) { return nil }
    }

    func matches(_ call: AssemblyCall, in council: VillageCouncil) -> Bool {
        guard council.mode.usesInquiries, call.encounter == nil, call.dissenters.isEmpty,
              call.occasion == kind.occasion, Set(call.cast).count == call.cast.count,
              call.cast.count >= 2 else { return false }
        return council.inquiries?.events.contains { event in
            event.tick == call.event && event.actor.id == call.cast[0] &&
                (event.peer == nil || event.peer?.id == call.cast[1]) &&
                event.policy == call.policy && (kind != .inspection || event.street == nil || event.street == call.street) &&
                Self(event) == self
        } == true
    }
}

extension VillageCouncil {
    /// Reserve named witnesses first. If they are working, skip this
    /// showing. A table can have observers, a lesson cannot change pupils.
    func fieldwork(at tick: Int, home: Visit, streets: [Visit], free: [Int], line: Lineage) -> AssemblyCall? {
        guard mode.usesInquiries, let ledger = inquiries else { return nil }
        for event in ledger.events.reversed() {
            guard event.tick > (lastAssemblyEvent ?? -1), event.tick < tick,
                  tick - event.tick <= SocialLedger.day, let detail = AssemblyFieldwork(event),
                  free.contains(event.actor.id) else { continue }
            let target = detail.kind == .inspection ? event.street ?? home : home
            guard streets.contains(target) else { continue }
            let occasion = detail.kind.occasion
            var cast = [event.actor.id]
            if let witness = event.peer {
                guard free.contains(witness.id), !cast.contains(witness.id) else { continue }
                cast.append(witness.id)
            }
            if detail.kind == .opening {
                // A councillor has asked someone else to investigate
                // the reporter's question. Invite all three if available.
                let file = ledger.active?.id == event.id ? ledger.active : ledger.closed.last { $0.id == event.id }
                if let lead = file?.investigator, free.contains(lead.id), !cast.contains(lead.id) {
                    cast.append(lead.id)
                }
            }
            let trades: [LifeTrade]
            switch detail.kind {
            case .inspection: trades = [.carpenter, .clockmaker, .fisher, .smith]
            case .archive: trades = [.teacher, .elder, .post]
            default: trades = []
            }
            let observers = free.filter { id in
                line.person(id)?.trade.map(trades.contains) == true
            } + seats.map(\.person.id) + free
            for observer in observers where free.contains(observer) && !cast.contains(observer) {
                if cast.count == occasion.places.upperBound { break }
                cast.append(observer)
            }
            guard occasion.places.contains(cast.count) else { continue }
            return AssemblyCall(occasion: occasion, street: target, start: tick, event: event.tick, cast: cast,
                                policy: event.policy, dissenters: [], fieldwork: detail)
        }
        return nil
    }
}
