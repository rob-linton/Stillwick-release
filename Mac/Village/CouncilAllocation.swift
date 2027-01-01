/// Only priority, stricter contribution limits and a bounded rebate can
/// change. Inspection, consent, the cart, required skill and meals remain
/// hard constraints for every policy, including hypothetical forecasts.
extension VillageCouncil {
    func rule(in season: VillageSeason) -> CouncilPolicy? {
        condition == .winter && season != .autumn && season != .winter ? nil : policy
    }

    func priority(_ item: CollectiveProject, wear: Int, recent: Visit?, season: VillageSeason = .spring) -> Int {
        guard mode != .off else { return 0 }
        let memory = wear == 3 && self.recent(\.closedHalfHours) >= 48 ? 6 : 0
        let bonus = Self.queueBonus(rule: rule(in: season), kind: item.kind, wear: wear, repair: item.repair,
                                    differentStreet: recent != nil && recent != item.street)
        return memory + bonus + (condition == .emergency && wear == 3 ? 64 : 0)
    }

    static func queueBonus(rule: CouncilPolicy?, kind: PlaceKind, wear: Int, repair: Bool, differentStreet: Bool) -> Int {
        switch rule {
        case .maintenance: return repair ? 24 : 0
        case .emergency: return wear == 3 ? 48 : 0
        case .rotation: return differentStreet ? 18 : 0
        case .winter: return kind == .bakery || kind == .pier ? 18 : 0
        case .festival: return kind == .festival ? 24 : 0
        case .teaching: return kind == .library ? 24 : 0
        default: return 0
        }
    }

    func allows(_ home: HouseAccount, recent: [CollectiveProject], season: VillageSeason) -> Bool {
        if condition == .meals && home.coins <= home.need + 4 { return false }
        switch rule(in: season) {
        case .thrift: return home.coins > home.need + 4
        case .winter where season == .autumn || season == .winter: return home.coins > home.need + 3
        case .fairness:
            return !recent.prefix(2).contains { $0.pledgedHomes.values.contains(home.home) }
        default: return true
        }
    }

    /// Earmarks refer to real contributions already in the co-operative.
    /// One available credit is used only on a later emergency. Never
    /// charge a household that has no valid pledge or pay from an empty fund.
    func reserve(in prior: [CollectiveProject], season: VillageSeason = .spring) -> Int {
        guard rule(in: season) == .reserve else { return 0 }
        let start = forecastStart ?? term?.started ?? 0
        var balance = 0
        for item in prior.reversed() where (item.authorised ?? -1) >= start {
            if condition == .winter, let paid = item.authorised {
                // A change of season cannot create credits retroactively.
                let date = VillageDate(ticks: paid).day
                let recorded = date == today.day ? today.season : history.last { $0.day == date }?.season
                if recorded != .autumn && recorded != .winter { continue }
            }
            balance = item.reimbursed == true ? max(0, balance - 1) : min(2, balance + 1)
        }
        return balance
    }
}

extension CollectiveLedger {
    var recentOrders: [CollectiveProject] {
        projects.filter { $0.authorised != nil }.sorted { ($0.authorised ?? 0) > ($1.authorised ?? 0) }
    }

    func inspectionOrder(_ council: VillageCouncil, places: VillagePlaces, season: VillageSeason) -> [CollectiveProject] {
        guard council.policy != nil || council.recent(\.closedHalfHours) >= 48 else { return projects }
        let street = recentOrders.first?.street
        func score(_ item: CollectiveProject) -> Int {
            let wear = places.sites.first { $0.kind == item.kind }?.wear ?? 0
            return council.priority(item, wear: wear, recent: street, season: season)
        }
        return projects.sorted { score($0) > score($1) }
    }
}
