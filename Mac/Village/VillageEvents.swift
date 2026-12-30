/// The date selects the celebration. A short harvest cannot supply a feast.
/// A welcome follows a real arrival recorded in the family register.
enum VillageEvents {
    static func celebration(on day: Int, hour: Int) -> StoryKind? {
        guard hour == 18, day % 90 < 7 else { return nil }
        switch VillageSeason(day: day) {
        case .spring: return .picnic
        case .summer: return .lanterns
        case .autumn: return .feast
        case .winter: return .fireside
        }
    }

    static func gathering(_ adults: [Villager], offers: [StoryProposal], lineage: Lineage,
                          recent: [StoryEvent], hour: Int) -> StoryProposal? {
        guard adults.count >= 2 else { return nil }
        let day = lineage.day
        if let newcomer = lineage.events.first(where: { event in
            event.kind == .arrival && adults.contains { $0.id == event.subject } &&
                !recent.contains { $0.kind == .traveller && $0.cast[1] == event.subject }
        }), let host = adults.first(where: { $0.id != newcomer.subject }) {
            return StoryProposal(kind: .traveller, cast: [host.id, newcomer.subject])
        }
        guard let kind = celebration(on: day, hour: hour),
              !recent.contains(where: { $0.day / 90 == day / 90 && $0.kind.gathering }) else { return nil }
        var seats = [Int]()
        if kind == .feast {
            guard let host = offers.last else { return nil }
            seats = host.cast
        }
        for adult in adults where seats.count < 4 && !seats.contains(adult.id) { seats.append(adult.id) }
        return StoryProposal(kind: kind, cast: seats)
    }
}
