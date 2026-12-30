struct PlaceFeatures: Equatable, Sendable {
    let interest, upkeep, quiet, recent, familiar, childhood, company, roots: Double

    init(_ actor: Villager, site: PlaceRecord, places: VillagePlaces, day: Int, line: Lineage) {
        let memory = places.memories.first { $0.person == actor.id && $0.site == site.id }
        let family = actor.parents + actor.grandparents + actor.carers
        let trait: Int
        switch site.kind {
        case .tree, .garden: trait = actor.generosity
        case .bench, .bakery, .festival: trait = actor.sociability
        default: trait = actor.curiosity
        }
        interest = actor.trade == site.kind.trade ? 1 : Double(trait) / 12
        upkeep = 1 - Double(site.wear) / 3
        quiet = Double(min(7, day - site.last)) / 7
        recent = day - (memory?.last ?? -7) < 3 ? 1 : 0
        familiar = Double(min(4, memory?.count ?? 0)) / 4
        childhood = memory?.childhood == true ? 1 : 0
        if let guest = memory?.companion { company = line.person(guest.id) == nil ? 1 : 0.65 }
        else { company = 0 }
        roots = family.contains(site.founder.id) || family.contains(site.dedication?.id ?? -1) ? 1 : 0
    }

    func score(remembering: Bool = true) -> Double {
        let attachment = remembering ? [familiar, childhood, company, roots] : [0,0,0,0]
        let values = [interest, upkeep, quiet, recent] + attachment
        guard values.allSatisfy({ (0...1).contains($0) }) else { return .nan }
        return zip(values, PlaceWeights.coefficients).reduce(0) { $0 + $1.0 * $1.1 }
    }

    static func rank(_ options: [Self], remembering: Bool = true) -> Int? {
        guard (2...8).contains(options.count), !Task.isCancelled else { return nil }
        let scores = options.map { $0.score(remembering: remembering) }
        guard scores.allSatisfy(\.isFinite), let best = scores.max(), scores.filter({ $0 == best }).count == 1
        else { return nil }
        return scores.firstIndex(of: best)
    }
}
