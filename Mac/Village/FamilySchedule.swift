/// Pin a gathering at departure. A display disappearing, a new memory at
/// half past or a restart cannot recast the people already on the street.
struct FamilyCall: Codable, Equatable {
    let street: Visit
    let occasion: FamilyOccasion
    let cast: [Int]
    var milestone: Int? = nil
}

extension VillageLife {
    private static let gatherings: [LifeKind: Int] = [
        .funeral: 10, .wedding: 11, .adoption: 13, .birth: 16, .courtship: 17
    ]

    /// Reserve a common hour before anyone sets out for work. A market
    /// sale that cannot happen must never take coins or hold stock.
    func leave(at hour: Int, continuing: Bool = false) -> [Neighbour]? {
        guard !lineage.events.isEmpty,
              let event = lineage.events.first(where: {
                  Self.gatherings[$0.kind] == hour || (hour == 18 && $0.kind == .lesson &&
                      (!shown.contains($0.id) || (continuing && appointment?.milestone == $0.id)))
              }) else { return nil }
        let invited = [event.subject] + [event.other].compactMap { $0 } + event.witnesses
        let away = invited.compactMap { id in
            lineage.person(id)?.trade.flatMap { Neighbour(rawValue: $0.rawValue) }
        }
        return away.isEmpty ? nil : away
    }

    func available(_ resident: Villager, in town: Neighbourhood) -> Bool {
        guard resident.stage(on: lineage.day) != .infant else { return false }
        guard let trade = resident.trade, let neighbour = Neighbour(rawValue: trade.rawValue) else { return true }
        return town.shift(neighbour) == nil
    }

    mutating func plan(_ town: Neighbourhood, at date: VillageDate) {
        appointment = nil
        let streets = town.district.visible
        guard (6...21).contains(date.hour), !streets.isEmpty else { return }
        let street = streets[(date.day + date.hour) % streets.count]
        let available = lineage.people.filter { self.available($0, in: town) }
        // Repairs take priority over the carpenter's ordinary stroll or
        // shift. Family milestones still use the full cast.
        let workshop = town.trade?.pins == 1 || (date.hour == 17 && town.trade?.needsBoard == true)
        let free = available.filter {
            $0.trade != .smith && $0.trade != .apprentice
                && ($0.trade != .carpenter || !workshop)
        }

        if date.hour == 20 {
            let offer = town.society.invitation
            let slot = offer?.day == date.day ? offer?.visitSlot : nil
            let visits = lineage.eveningVisits(on: date.day, legacySlot: slot != nil && offer?.visitList == nil)
            let visit = slot.flatMap { visits.indices.contains($0) ? visits[$0] : nil } ?? visits.first
            if let visit {
                let pair = visit.activity == .lesson ? [visit.guest, visit.host] : [visit.host, visit.guest]
                appointment = FamilyCall(street: street, occasion: visit.activity, cast: pair)
                return
            }
        }
        if date.hour >= 7, let (id, call) = ceremony(on: street, hour: date.hour, available: available) {
            shown.append(id)
            appointment = call
            return
        }

        if date.hour == 9 || date.hour == 14 {
            let pupils = free.filter { !$0.stage(on: lineage.day).grown }
            if !pupils.isEmpty {
                let pupil = pupils[date.day % pupils.count]
                let subject = date.hour == 14 ? pupil.studying ?? .teacher : .teacher
                if let tutor = free.first(where: { $0.trade == subject }) {
                    appointment = FamilyCall(street: street, occasion: .lesson, cast: [pupil.id, tutor.id])
                    return
                }
            }
        }
        if [12, 16, 18].contains(date.hour) {
            let couples = free.filter { person in
                guard let id = person.partner ?? person.guardian else { return false }
                return free.contains(where: { $0.id == id })
            }
            if !couples.isEmpty {
                let a = couples[(date.day + date.hour) % couples.count]
                if let b = a.partner ?? a.guardian {
                    appointment = FamilyCall(street: street, occasion: .stroll, cast: [a.id, b])
                    return
                }
            }
        }
        guard date.hour < 19 else { return }
        let shifts: [LifeTrade] = [.florist, .carpenter, .doctor, .teacher, .clockmaker, .musician]
        let trade = shifts[(date.hour + date.day - 1) % shifts.count]
        if let person = free.first(where: { $0.trade == trade }),
           date.hour >= 12 || !lineage.events.contains(where: {
               ($0.kind == .retirement || $0.kind == .death) && $0.trade == trade
           }) {
            appointment = FamilyCall(street: street, occasion: .work, cast: [person.id])
        }
    }

    private func ceremony(on street: Visit, hour: Int, available: [Villager]) -> (Int, FamilyCall)? {
        let ids = Set(available.map(\.id))
        let priority: [LifeKind] = [.funeral, .wedding, .birth, .adoption, .succession,
                                   .retirement, .courtship, .inheritance, .arrival, .lesson]
        guard !lineage.events.isEmpty else { return nil }
        // If the baker and pupil have had no earlier opening, protect
        // the last daylight hour without cancelling morning deliveries.
        let reserved = hour == 18 ? [.lesson] : priority.filter { Self.gatherings[$0] == hour }
        for kind in reserved + priority {
            if let reserved = Self.gatherings[kind], reserved > hour { continue }
            for event in lineage.events where event.kind == kind && !shown.contains(event.id) {
                guard let occasion = FamilyOccasion(rawValue: event.kind.rawValue) else { continue }
                let other = event.other.map { [$0] } ?? []
                var cast: [Int]
                switch kind {
                case .death, .departure: continue
                case .funeral: cast = (other + event.witnesses).filter(ids.contains)
                case .inheritance: cast = other
                case .birth: cast = other + event.witnesses
                case .adoption: cast = other + [event.subject] + event.witnesses
                case .wedding: cast = [event.subject] + other + event.witnesses
                case .succession, .retirement:
                    cast = [event.subject] + other.filter { lineage.person($0) != nil }
                default: cast = [event.subject] + other
                }
                guard !cast.isEmpty, cast.allSatisfy(ids.contains) else { continue }
                return (event.id, FamilyCall(street: street, occasion: occasion,
                                             cast: Array(cast.prefix(5)), milestone: event.id))
            }
        }
        return nil
    }
}
