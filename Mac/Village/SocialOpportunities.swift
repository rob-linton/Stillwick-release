/// Reserve work and ceremonies first. Nearby free neighbours supply a
/// short menu. Its order never depends on which monitor is on the left.
struct StoryPlan: Equatable {
    static let hours = [10, 15, 18]
    let options: [StoryProposal]
    let fallback: StoryProposal?

    init(life: VillageLife, town: Neighbourhood, homes: HouseholdEconomy, recent: [StoryEvent], tick: Int) {
        let date = VillageDate(ticks: tick), lineage = life.lineage
        guard Self.hours.contains(date.hour), life.appointment?.milestone == nil else {
            options = []; fallback = nil; return
        }
        let free = lineage.people.filter {
            $0.trade != .smith && $0.trade != .apprentice &&
                ($0.trade != .carpenter || town.trade?.pins != 1) && life.available($0, in: town)
        }
        let grown = free.filter { $0.stage(on: lineage.day).grown }
        guard grown.count >= 2 else { options = []; fallback = nil; return }
        let start = (date.day * 7 + date.hour * 3) % grown.count
        let adults = Array(grown[start...] + grown[..<start])
        let offers = Reciprocity(history: recent, today: date.day).offers(adults, homes: homes)
        if let gathering = VillageEvents.gathering(adults, offers: offers, lineage: lineage,
                                                   recent: recent, hour: date.hour) {
            options = [gathering]; fallback = gathering; return
        }
        let company = Self.company(adults, free: free, lineage: lineage, town: town, date: date)
        let all = company + offers
        options = all
        // When the worker rests the village still honours earlier kindness,
        // attends bereaved neighbours and spends time with family.
        let prior = recent.last?.kind
        let fresh = all.filter { $0.kind != prior }
        if let care = fresh.first(where: { $0.kind == .comfort }), date.hour == 18 {
            fallback = care
        } else if date.hour == 15 && !offers.isEmpty {
            let returns = offers.filter { $0.cause != nil }
            let gifts = returns.isEmpty || date.day % 3 == 0 ? offers : returns
            fallback = gifts[date.day % gifts.count]
        } else {
            let social = company.filter { $0.kind != prior }
            let list = social.isEmpty ? company : social
            fallback = list[(date.day + date.hour) % list.count]
        }
    }

    private static func company(_ adults: [Villager], free: [Villager], lineage: Lineage,
                                town: Neighbourhood, date: VillageDate) -> [StoryProposal] {
        var result = [StoryProposal]()
        func pair(_ kind: StoryKind, _ first: Int, _ next: Int) {
            result.append(StoryProposal(kind: kind, cast: [first, next]))
        }
        if let grieving = adults.first(where: { $0.grievingUntil > lineage.day }),
           let caller = adults.filter({ $0.id != grieving.id }).max(by: {
               lineage.affinity($0.id, toward: grieving.id) < lineage.affinity($1.id, toward: grieving.id)
           }) { pair(.comfort, caller.id, grieving.id) }
        if let carer = adults.first(where: { adult in free.contains { $0.guardian == adult.id } }),
           let child = free.first(where: { $0.guardian == carer.id }) {
            pair(.escort, carer.id, child.id)
        }
        if let spouse = adults.first(where: { a in adults.contains { $0.id == a.partner } }),
           let partner = spouse.partner { pair(.flowers, spouse.id, partner) }

        let first = adults[0], others = adults.dropFirst()
        let friend = others.max { lineage.affinity(first.id, toward: $0.id) < lineage.affinity(first.id, toward: $1.id) }!
        let familiar = lineage.affinity(first.id, toward: friend.id) > 0
        pair(familiar ? .walk : .wave, first.id, friend.id)
        let quiet = adults.min { ($0.sociability + $0.id % 3) < ($1.sociability + $1.id % 3) }!
        let host = adults.first { $0.id != quiet.id }!
        pair(.tea, host.id, quiet.id)
        for a in adults {
            guard let role = a.trade.flatMap({ Neighbour(rawValue: $0.rawValue) }) else { continue }
            if let rival = adults.first(where: { b in
                guard let other = b.trade.flatMap({ Neighbour(rawValue: $0.rawValue) }),
                      role != other else { return false }
                return town.relationship(role, toward: other).rivalry > 0
            }) {
                pair(.rivalry, a.id, rival.id)
                break
            }
        }
        return result
    }

    func accepts(_ choice: StoryChoice, revision: Int) -> Bool {
        choice.revision == revision && options.count > 1 &&
            options.indices.contains(choice.label) && options[choice.label] == choice.proposal
    }
}
