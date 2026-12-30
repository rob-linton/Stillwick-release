import Foundation

extension HelpTests {
    private typealias Fields = [String: Any]

    private static func forget(_ mark: Int, in state: VillageState) throws -> VillageState {
        var raw = try JSONSerialization.jsonObject(with: JSONEncoder().encode(state)) as! Fields
        var town = raw["neighbourhood"] as! Fields
        var history = town["history"] as! Fields
        var memories = history["memories"] as! Fields
        let entries = memories["events"] as! [Fields]
        let rest = entries.filter { ($0["i"] as? Int) != mark || ($0["p"] as? Int) != Person.baker.rawValue }
        precondition(rest.count == entries.count - 1)
        memories["events"] = rest
        history["memories"] = memories
        town["history"] = history
        raw["neighbourhood"] = town
        return try JSONDecoder().decode(VillageState.self, from: JSONSerialization.data(withJSONObject: raw))
    }

    /// Keep the carrier's own account and the unmodified social tie.
    /// Drop exactly one recollection, with every loaf and coin unchanged.
    static func memoryPair() throws {
        var original = firstDay()
        original.advance(24 * hour, streets: streets)
        let a = HelpRequest(original)!.plan
        let letter = a.facts.first { $0.kind == .received && $0.other == .post }!
        precondition(letter.day == 1 && VillageDate(ticks: letter.mark / 16).hour == 15)
        var other = try forget(letter.mark, in: original)
        precondition(other.valid && other.neighbourhood.market == original.neighbourhood.market)
        let b = HelpRequest(other)!.plan
        precondition(a.fallback == b.fallback && a.options.map(\.recipient) == b.options.map(\.recipient))
        let gift = a.choice(at: rank(a)!)!, stay = b.choice(at: rank(b)!)!
        precondition(gift.recipient == .post && stay.recipient == nil)
        original.record(gift)
        other.record(stay)
        precondition(original.valid && other.valid)
        original.advance(hour, streets: streets)
        other.advance(hour, streets: streets)
        let given = original.neighbourhood.market, retained = other.neighbourhood.market
        precondition(original.valid && other.valid && given.loaves + 1 == retained.loaves)
        precondition(given.homes.portions(.post) == retained.homes.portions(.post) + 1)
        precondition(original.shift(.baker)?.partner == .post && other.shift(.baker)?.partner == nil)
        print("Day 2, letter", letter.mark, "remembered. The carrier receives a loaf.",
              "Without that memory the baker stays at the counter.")
    }

    /// The projected village receives a label only. Its rules, street
    /// schedule and reservations must agree through the next settlement.
    static func replay() throws {
        var accepted = 0, abstained = 0, needed = 0, delayed = 0, stayed = 0, changed = 0
        var destinations = Set<Neighbour>()
        for seed in 1...8 {
            var state = VillageState(seed: UInt64(seed), streets: streets)
            state.setPace(.generations)
            state.advance(5 * hour + half, streets: streets)
            for _ in 0..<24 {
                let day = state.date.day
                var rules = state
                rules.advance(hour, streets: streets)
                let fallback = rules.neighbourhood.society.help
                var proxy = living(state)
                if let request = HelpRequest(state), let label = rank(request.plan) {
                    let choice = request.plan.choice(at: label)!
                    accepted += 1
                    if choice.cartDelayed { delayed += 1 }
                    if let recipient = choice.recipient { destinations.insert(recipient) } else { stayed += 1 }
                    if choice.recipient != (fallback?.day == day ? fallback?.recipient : nil) { changed += 1 }
                    let reversed = Array(request.plan.options.map(\.features).reversed())
                    precondition(HelpFeatures.rank(reversed) == reversed.count - label - 1)
                    proxy.project(choice.signal!)
                    state.record(choice)
                } else {
                    abstained += 1
                    if fallback?.day == day { needed += 1 }
                }
                precondition(proxy.state == state && state.valid)
                var replay = try JSONDecoder().decode(VillageState.self, from: JSONEncoder().encode(state))
                replay.advance(hour, streets: streets)
                state.advance(half, streets: streets)
                precondition(state.valid && Neighbour.allCases.filter { state.shift($0) != nil }.count <= 4)
                state.advance(half, streets: streets)
                precondition(state == replay && state.valid && rules.valid)
                state.advance(23 * hour, streets: streets)
            }
        }
        precondition(accepted > 0 && stayed > 0 && changed > 0 && needed > 0 && delayed > 0)
        precondition(destinations.contains(.merchant) && destinations.contains(.post))
        print("192 noons. Accepted", accepted, "of which delayed", delayed, "stayed", stayed,
              "changed recipient vs rules", changed, "rules only", abstained, "including meals", needed)
    }
}
