/// A kit buys three work sessions. A paid parcel is used only once.
/// Cash orders go through the household co-operative, and pause when
/// the market cart cannot bring in materials.
extension VillagePlaces {
    mutating func provision(_ tick: Int, life: VillageLife, town: Neighbourhood,
                            homes: inout HouseholdEconomy, post: PostOffice) {
        let line = life.lineage, date = VillageDate(ticks: tick)
        let lanes = town.district.visible
        guard !lanes.isEmpty else { return }
        if sites.count < PlaceKind.allCases.count,
           !sites.contains(where: { !$0.built && lanes.contains($0.street) }),
           sites.last.map({ VillageDate(ticks: $0.start).day < date.day }) ?? true {
            let death = life.recent.last { $0.kind == .death }
            let order: [PlaceKind] = [.bench, .clock, .garden, .library, .pier, .bakery, .festival, .tree]
            if let kind = order.first(where: { kind in
                (kind != .tree || death != nil) && !sites.contains(where: { $0.kind == kind }) && line.holder(kind.trade) != nil
            }), let maker = line.holder(kind.trade) {
                let lane = lanes.min { a, b in
                    sites.filter { $0.street == a }.count < sites.filter { $0.street == b }.count
                }!
                var site = PlaceRecord(id: sites.count, kind: kind, street: lane, founder: PlacePerson(maker),
                                       day: line.day, start: tick, custodian: PlacePerson(maker))
                if kind == .tree, let death { site.dedication = PlacePerson(id: death.subject, look: death.appearance) }
                sites.append(site)
            }
        }
        guard town.trade?.condition == .ready else { return }
        for i in sites.indices where sites[i].supplies == 0 && lanes.contains(sites[i].street) {
            let project = sites[i]
            guard !project.built || project.wear >= 2 else { continue }
            var sponsors = [(Int, PlacePerson)]()
            for account in homes.accounts.indices {
                let purse = homes.accounts[account]
                guard purse.coins > purse.need + 2,
                      !post.goals.contains(where: { $0.status.active && purse.members.contains($0.owner) }),
                      let donor = purse.members.compactMap(line.person).first(where: { $0.stage(on: line.day).grown })
                else { continue }
                sponsors.append((account, PlacePerson(donor)))
            }
            let count = project.built ? 1 : 2
            guard sponsors.count >= count else { continue }
            // Rotate the first household asked, including on repair days.
            let first = (date.day + i) % sponsors.count
            for offset in 0..<count {
                let (index, donor) = sponsors[(first + offset) % sponsors.count]
                homes.spend(1, at: index)
                if !project.built { sites[i].contributors.append(donor) }
            }
            sites[i].supplies = project.built ? 1 : 3
            break
        }
    }

    mutating func receive(_ tick: Int, post: PostOffice) {
        guard let entry = post.log.last, entry.tick == tick, entry.step == .finished,
              let id = entry.letter, let parcel = post.letters.first(where: { $0.id == id && $0.cargo && $0.phase == .read }),
              let goal = post.goals.first(where: { $0.id == parcel.goal && $0.status == .fulfilled }) else { return }
        // A tackle parcel already replaced the fisher’s tackle in MailDispatch.
        guard goal.kind == .garden || goal.kind == .bench else { return }
        let kind: PlaceKind = goal.kind == .garden ? .garden : .bench
        if let i = sites.firstIndex(where: { $0.kind == kind }), sites[i].supplies == 0 {
            sites[i].letter = id
            sites[i].supplies = sites[i].built ? 1 : 3
        }
    }
}
