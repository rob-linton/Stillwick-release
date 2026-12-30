import Foundation

/// Only the latest invitation is needed for replay. Older visits survive
/// as individual memories. The host must have witnessed the cited events.
struct Invitation: Codable, Equatable {
    static let guests: [Neighbour] = [.baker, .elder, .post, .fisher, .fruit]
    static let rules = "visits-v1"
    let day: Int
    let guest: Neighbour
    let provider: String
    let evidence: [Int]
    var visitSlot: Int? = nil
    // A Stage 08 confirmation indexes a list that could include a pupil.
    // Preserve that list for an outstanding confirmation only.
    enum VisitList: String, Codable { case adults }
    var visitList: VisitList? = nil

    var valid: Bool {
        (visitSlot.map { (0..<5).contains($0) && provider == TeaRanker.version } ?? true)
            && (visitList == nil || visitSlot != nil)
            && Self.guests.contains(guest) && (1...24_000_000).contains(day) && (provider == Self.rules || provider == TeaRanker.version)
            && evidence.count <= Recollections.capacity && Set(evidence).count == evidence.count
            && evidence.allSatisfy {
                guard (0...16_000_000_000_015).contains($0) else { return false }
                let when = VillageDate(ticks: $0/16)
                return when.day < day || (when.day == day && when.hour < 19)
            }
    }
}

/// Stateless input to a single classification. A stale reply cannot be
/// applied to a different village, day, market revision or set of witnesses.
struct TeaRequest: Equatable {
    let village: UUID
    let day, revision: Int
    let options: [TeaFeatures]
    let facts: [Recollection]
    let visits: [EveningVisit]

    init?(_ state: VillageState) {
        let town = state.neighbourhood, date = state.date
        guard date.hour == 18, date.minute >= 30, date.minute < 58,
              town.society.invitation?.day != date.day else { return nil }
        village = state.village
        day = date.day
        revision = town.revision
        visits = state.lineage.eveningVisits(on: day)
        facts = town.society.memories.known(to: .tea)
        options = Invitation.guests.map { town.features(for: $0, on: date.day) }
    }

    func invitation(label: Int, visit: Int? = nil) -> Invitation? {
        guard visit.map({ visits.indices.contains($0) }) ?? true, Invitation.guests.indices.contains(label) else { return nil }
        let guest = Invitation.guests[label]
        return Invitation(day: day, guest: guest, provider: TeaRanker.version, evidence: facts.map(\.mark),
                          visitSlot: visit, visitList: visit == nil ? nil : .adults)
    }
}

extension Neighbourhood {
    func relationship(_ person: Neighbour, toward other: Neighbour) -> Acquaintance {
        Acquaintance(Person(person), toward: Person(other), memories: society.memories,
                     affection: friends.affection(person, for: other))
    }

    func features(for guest: Neighbour, on day: Int) -> TeaFeatures {
        let bond = relationship(.tea, toward: guest)
        let heard = society.memories.known(to: .tea).filter { $0.other == Person(guest) }
        let latest = heard.map(\.day).max()
        let lastTea = heard.filter { $0.kind == .tea }.map(\.day).max()
        let host = Person.tea.character
        func fraction(_ value: Int) -> Double { Double(min(10, max(0, value))) / 10 }
        return TeaFeatures(affection: fraction(bond.affection), trust: fraction(bond.trust),
            familiarity: fraction(bond.familiarity), gratitude: fraction(bond.gratitude),
            hardship: heard.contains { $0.kind == .disappointed } ? 1 : 0,
            mentorship: bond.mentor ? 1 : 0, rivalry: fraction(bond.rivalry),
            attraction: bond.interest ? 1 : 0, metToday: latest == day ? 1 : 0,
            recentTea: lastTea.map { 1 / Double(max(1,day-$0)) } ?? 0,
            longAbsence: latest.map { fraction(day-$0) } ?? 0,
            outgoing: fraction(host.sociability), generous: fraction(host.generosity), curious: fraction(host.curiosity))
    }
}
