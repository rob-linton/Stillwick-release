import Foundation

/// A single free counter at noon. The oven always has work and the
/// neighbouring shopkeepers can receive bread only with room at home.
struct HelpPlan: Equatable {
    struct Option: Equatable {
        let recipient: Neighbour?
        let features: HelpFeatures
    }

    let day: Int
    let options: [Option]
    let facts: [Recollection]
    let delayed: Bool

    init(_ town: Neighbourhood, day: Int, releasing choice: HelpChoice? = nil) {
        self.day = day
        var market = town.market
        if let choice { market.reserve(choice.call, releasing: true) }
        let delay = town.trade?.broken == true
        delayed = delay
        let eligible = HelpChoice.neighbours.filter { market.possible(.provision($0), day: day) }
        // A household without a meal has first claim. With only one
        // such claim, serve it by rule and skip the worker entirely.
        let empty = eligible.filter { market.homes.portions($0.home) == 0 }
        let recipients = empty.isEmpty ? eligible : empty
        let witnessed = town.society.memories.known(to: .baker).filter { fact in
            (fact.kind == .received || fact.kind == .helped || fact.kind == .disappointed) &&
                recipients.contains { Person($0) == fact.other }
        }
        facts = witnessed
        var list = empty.isEmpty ? [Option(recipient: nil, features: .counter)] : []
        for recipient in recipients {
            let known = witnessed.filter { $0.other == Person(recipient) }
            func recency(_ kind: Recollection.Kind) -> Double {
                guard let last = known.first(where: { $0.kind == kind }) else { return 0 }
                return 1 / Double(max(1, day - last.day))
            }
            let urgent = market.homes.portions(recipient.home) == 0
            let features = HelpFeatures(delivery: 1, bare: urgent ? 1 : 0,
                stranded: delay && recipient != .fruit ? 1 : 0,
                kindness: recency(.received), repeated: recency(.helped),
                missed: recency(.disappointed),
                familiar: Double(min(12, town.friends.affection(.baker, for: recipient))) / 12,
                thin: market.loaves <= 4 ? 1 : 0, emptyBin: market.flour == 0 ? 1 : 0)
            list.append(Option(recipient: recipient, features: features))
        }
        options = list
    }

    func allows(_ choice: HelpChoice) -> Bool {
        if !choice.modelled { return choice == fallback }
        return options.indices.contains { self.choice(at: $0) == choice }
    }

    /// Without a local decision, take a spare loaf to the first empty
    /// table. Otherwise leave the usual walk and tea break undisturbed.
    var fallback: HelpChoice? {
        guard let person = options.first(where: { $0.features.bare == 1 })?.recipient else { return nil }
        return HelpChoice(day: day, recipient: person, provider: HelpChoice.rules,
                          evidence: [], cartDelayed: delayed)
    }

    func choice(at label: Int) -> HelpChoice? {
        guard options.count > 1, options.indices.contains(label) else { return nil }
        return HelpChoice(day: day, recipient: options[label].recipient, provider: HelpWeights.version,
                          evidence: facts.map(\.mark), cartDelayed: delayed)
    }
}

struct HelpRequest: Equatable {
    static let hour = 11
    let village: UUID
    let revision: Int
    let plan: HelpPlan

    init?(_ state: VillageState) {
        let date = state.date, town = state.neighbourhood
        guard date.hour == Self.hour, (30..<58).contains(date.minute),
              town.society.help?.day != date.day else { return nil }
        let lunch = HelpPlan(town, day: date.day)
        guard lunch.options.count > 1 else { return nil }
        village = state.village
        revision = town.revision
        plan = lunch
    }
}
