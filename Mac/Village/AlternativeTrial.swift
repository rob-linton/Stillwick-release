/// Freeze only the publicly ranked bids. Re-run the priority calculation
/// against the same roster. This cannot create an order or a new pledge.
struct AlternativeTrial: Codable, Equatable {
    struct Bid: Codable, Equatable {
        let id: Int
        let place: PlaceKind
        let street: Visit
        let repair: Bool
        let wear, score, actual: Int
    }
    let tick, selected: Int
    let options: [Bid]
    let recent: Visit?
    let prolonged: Bool

    static let rules: [CouncilPolicy?] = [nil, .maintenance, .emergency, .rotation, .teaching, .festival]

    func first(_ rule: CouncilPolicy?) -> Bid? {
        func rank(_ bid: Bid) -> Int {
            bid.score + (bid.wear == 3 && prolonged ? 6 : 0) +
            VillageCouncil.queueBonus(rule: rule, kind: bid.place, wear: bid.wear,
                                      repair: bid.repair, differentStreet: recent != nil && recent != bid.street)
        }
        return options.max { rank($0) < rank($1) }
    }

    var variants: [String] {
        Self.rules.compactMap { rule in
            guard let lead = first(rule) else { return nil }
            return (rule?.title ?? "Ordinary queue") + " → " + lead.place.title
        }
    }
    var changed: Bool { Self.rules.contains { first($0)?.id != selected } }
    var text: String {
        let chosen = options.first { $0.id == selected }?.place.title ?? "Public work"
        let count = Self.rules.filter { first($0)?.id != selected }.count
        return "\(chosen) received the cart. \(count) of \(Self.rules.count) priority tests ranked another bid first, holding the original bids fixed."
    }
    func valid(at now: Int) -> Bool {
        tick > 0 && tick <= now && (2...10).contains(options.count) &&
            Set(options.map(\.id)).count == options.count && options.allSatisfy {
                $0.id > 0 && (0...3).contains($0.wear) && (-1024...1_000_000_000).contains($0.score) &&
                ($0.score...($0.score + 128)).contains($0.actual)
            } && options.max { $0.actual < $1.actual }?.id == selected
    }
}

extension ResearchLedger {
    mutating func keep(_ trial: AlternativeTrial) {
        if comparisons.count == 24 { comparisons.removeFirst() }
        comparisons.append(trial)
        if trial.changed { publish(trial.tick, "Cart review", trial.text) }
    }
}
