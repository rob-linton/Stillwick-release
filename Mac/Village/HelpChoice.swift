/// Only the latest noon plan is needed by the scene. The ordinary market
/// reservation owns the loaf and the encounter owns each person's account.
struct HelpChoice: Codable, Equatable {
    let day: Int
    let recipient: Neighbour?
    let provider: String
    let evidence: [Int]
    let cartDelayed: Bool

    var modelled: Bool { provider == HelpWeights.version }
    var call: MarketCall { recipient.map(MarketCall.provision) ?? .work(.baker) }
    static let rules = "lunch-stock-v1"
    static let neighbours: [Neighbour] = [.merchant, .post, .fruit]

    var valid: Bool {
        guard (1...24_000_000).contains(day), recipient.map(Self.neighbours.contains) ?? true,
              modelled || (provider == Self.rules && recipient != nil && evidence.isEmpty),
              evidence.count <= Recollections.capacity, Set(evidence).count == evidence.count else { return false }
        return evidence.allSatisfy {
            guard (0...16_000_000_000_015).contains($0) else { return false }
            let when = VillageDate(ticks: $0 / 16)
            return when.day < day || (when.day == day && when.hour <= HelpRequest.hour)
        }
    }

    // Tea and evening labels end at 1,490,000,004. Noon uses fixed
    // recipients, so even a shorter shelf list cannot renumber a choice.
    private static let base = 1_500_000_000
    var signal: Int? {
        guard valid, modelled else { return nil }
        let slot = recipient.flatMap(Self.neighbours.firstIndex) ?? -1
        return Self.base + day * 10 + slot + 1
    }

    static func read(_ token: Int) -> (day: Int, recipient: Neighbour?)? {
        guard token > base else { return nil }
        let day = (token - base) / 10, slot = (token - base) % 10
        guard (1...24_000_000).contains(day), slot <= neighbours.count else { return nil }
        return (day, slot == 0 ? nil : neighbours[slot - 1])
    }
}

extension Neighbourhood {
    func validHelp(at tick: Int) -> Bool {
        let date = VillageDate(ticks: tick)
        let lunch = bookings.contains { if case .provision = $0.call { return true }; return false }
        guard let choice = society.help else { return !lunch }
        guard choice.valid, choice.day <= date.day else { return false }
        guard choice.day == date.day else { return !lunch }
        guard date.hour >= HelpRequest.hour else { return false }
        if date.hour == HelpRequest.hour {
            guard date.minute >= 30, choice.modelled, !lunch, market.valid() else { return false }
            return HelpPlan(self, day: date.day).allows(choice)
        }
        guard date.hour == 12 else { return !lunch }
        guard bookings.contains(where: { !$0.waiting && $0.call == choice.call }),
              lunch == (choice.recipient != nil) else { return false }
        // The handover can replace a previous memory in either household.
        if date.minute < 30 {
            guard market.valid() else { return false }
            return HelpPlan(self, day: date.day, releasing: choice).allows(choice)
        }
        return true
    }
}
