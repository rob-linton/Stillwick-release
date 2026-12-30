import Foundation

/// Forecast one watched date, after any midnight change of household.
/// Each bit belongs to a permanent ID in the frozen register order.
struct OutlookRequest: Equatable {
    struct Contact: Codable, Equatable {
        let person: Int
        let other: Int?
        // Some dates open with a family reunion or a lesson. Such
        // meetings predate the forecast and cannot earn a correct guess.
        let prior: [Int]
        func met(in line: Lineage) -> Bool {
            if let other { return line.bond(person, other)?.last == line.day }
            return line.bonds.contains {
                guard $0.last == line.day, $0.a == person || $0.b == person else { return false }
                return !prior.contains($0.a == person ? $0.b : $0.a)
            }
        }
    }

    let village: UUID
    let revision: Int
    let contacts: [Contact]

    init?(_ state: VillageState) {
        guard state.date.hour == 0, (30..<58).contains(state.date.minute),
              state.outlook.signal == nil else { return nil }
        village = state.village
        revision = state.neighbourhood.revision
        let line = state.lineage
        contacts = state.minds.residents.map { mind in
            let prior = line.bonds.compactMap { bond -> Int? in
                guard bond.last == line.day else { return nil }
                if bond.a == mind.person { return bond.b }
                return bond.b == mind.person ? bond.a : nil
            }
            let trusted = mind.beliefs.filter { line.person($0.other) != nil && !prior.contains($0.other) }.max {
                $0.confidence * $0.trust < $1.confidence * $1.trust
            }?.other
            let target = mind.intention.target.flatMap { prior.contains($0) ? nil : line.person($0)?.id } ?? trusted
            return Contact(person: mind.person, other: target, prior: prior)
        }
    }

    func permits(_ mask: Int) -> Bool {
        !contacts.isEmpty && contacts.count <= 24 && (0..<(1 << contacts.count)).contains(mask)
    }

    /// The whole forecast travels on one confirmed renewal. No personal
    /// records travel in the notification. Repeated or stale replies are inert.
    private static let first = 32_000_000_000, stride = 1 << 24
    static func signal(_ revision: Int, mask: Int) -> Int { first + revision * stride + mask }

    static func read(_ code: Int) -> (revision: Int, mask: Int)? {
        guard code >= first else { return nil }
        let value = code - first
        let revision = value / stride
        guard revision <= 1_000_000_000_000 / NeighbourShift.midpoint, revision % 48 == 37 else { return nil }
        return (revision, value % stride)
    }
}
