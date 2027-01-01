/// A single reservation for the street. Seats and votes may change while
/// the attendees are on their way, so keep both the cast and the subject.
struct AssemblyCall: Codable, Equatable {
    enum Occasion: String, Codable, CaseIterable {
        case petition, council, notice, handover

        var places: ClosedRange<Int> { self == .council ? 3...4 : 2...2 }
    }

    let occasion: Occasion
    let street: Visit
    let start, event: Int
    let cast: [Int]
    let policy: CouncilPolicy?
    let dissenters: [Int]
    var encounter: AssemblyEncounter?
    var fieldwork: AssemblyFieldwork?
}

extension VillageCouncil {
    func validAssembly(in state: VillageState) -> Bool {
        guard let start = lastAssembly, let source = lastAssemblyEvent else {
            return lastAssembly == nil && lastAssemblyEvent == nil && assembly == nil
        }
        let hour = NeighbourShift.duration
        guard mode.hasCouncil, start > 0, start <= state.elapsed, start.isMultiple(of: hour),
              (8...17).contains(VillageDate(ticks: start).hour), source >= 0, source < start,
              start - source <= 24 * hour else { return false }
        guard let call = assembly else { return state.elapsed - start >= hour }
        let appointment = state.life.appointment
        return start == call.start && source == call.event && state.elapsed - start < hour &&
            appointment?.occasion == .visit && appointment?.milestone == nil &&
            call.cast == appointment?.cast && call.street == appointment?.street &&
            call.occasion.places.contains(call.cast.count) &&
            call.cast.allSatisfy { id in
                guard let resident = state.lineage.person(id) else { return false }
                return SocialLedger.mobile(resident, day: state.lineage.day)
            } &&
            Set(call.dissenters).isSubset(of: Set(call.cast)) &&
            Set(call.dissenters).count == call.dissenters.count &&
            state.date.hour * 60 + 30 < state.season.sunset &&
            state.collective.call == nil && state.stories.current == nil &&
            state.post.call == nil && state.places.call == nil && sourced(call)
    }

    private func sourced(_ call: AssemblyCall) -> Bool {
        if let fieldwork = call.fieldwork { return fieldwork.matches(call, in: self) }
        if let encounter = call.encounter { return encounter.matches(call, in: self) }
        // Keep a physical transfer tied to the actual two office holders,
        // including when an election and its handover share a timestamp.
        return events.contains { event in
            guard event.tick == call.event && event.policy == call.policy,
                  event.choice?.isInquiry != true else { return false }
            switch call.occasion {
            case .handover:
                return event.kind == .succession && call.cast.first == event.actor.id &&
                    call.cast.last == event.partner
            case .notice:
                return event.kind == .election || event.kind == .enacted ||
                    event.kind == .vote && (event.choice == nil || event.choice == .decline)
            case .petition:
                return event.kind == .vote && event.choice != nil &&
                    event.choice != .decline && event.choice != .wait
            case .council:
                return [.argument, .vote, .review].contains(event.kind) && event.choice != .wait
            }
        }
    }
}
