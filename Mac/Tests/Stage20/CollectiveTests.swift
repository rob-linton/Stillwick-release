import Foundation

/// Run with engine sources only. Use disposable ledgers, never the app's file.
@main enum CollectiveTests {
    static let all = District(StreetPanel.allCases)
    static let half = NeighbourShift.midpoint

    static func main() throws {
        try consent()
        try fallback(seed: 71, days: 36, changing: false)
        try fallback(seed: 142, days: CommandLine.arguments.contains("--long") ? 500 : 32, changing: true)
    }

    static func consent() throws {
        var village = VillageState(seed: 71, streets: all)
        village.useStage20Policy()
        village.advance(2 * half, streets: all)
        let before = village.homes
        let author = village.lineage.holder(.teacher)!
        let plan = village.collective.issue(for: author.id, in: village)!
        precondition(plan.choices == [.propose, .wait] && plan.project.kind == .library)
        precondition(village.applyCollective(.propose, id: plan.id, actor: author.id,
                                             at: village.elapsed, source: "Qwen3 14B"))
        precondition(!village.applyCollective(.propose, id: plan.id, actor: author.id,
                                              at: village.elapsed, source: "Qwen3 14B"))
        precondition(village.homes == before && village.collective.projects.count == 1 && village.valid)
        village.advance(half, streets: all)
        var ledger = village.collective
        let payer = village.lineage.people.first {
            ledger.issue(for: $0.id, in: village)?.choices.contains(.supply) == true
        }!
        let pledge = ledger.issue(for: payer.id, in: village)!
        precondition(pledge.id == plan.id)
        var opposition = ledger
        opposition.record(.object, for: payer, issue: pledge, at: village.elapsed, source: "Neighbours")
        precondition(opposition.projects[0].opponents == [PlacePerson(payer)])
        precondition(opposition.events.last?.tally == "1 for, 1 against")
        ledger.record(.supply, for: payer, issue: pledge, at: village.elapsed, source: "Neighbours")
        precondition(ledger.projects[0].suppliers == [PlacePerson(payer)])
        precondition(ledger.events.last?.hasModel == false)
        precondition(ledger.projects[0].pledgedHomes[payer.id] == payer.home)
        var moved = ledger
        moved.projects[0].pledgedHomes[payer.id] = payer.home + 1
        precondition(!moved.valid(in: village))
        var places = village.places, funds = village.homes
        moved.open(village.elapsed + half, life: village.life, town: village.neighbourhood,
                   places: &places, homes: &funds, post: village.post)
        precondition(moved.projects[0].contributors.isEmpty && moved.projects[0].pledgedHomes.isEmpty)
        precondition(funds == village.homes && moved.events.last?.note.contains("household changed") == true)
        village.advance(5 * half, streets: all)
        let withdrawal = ledger.issue(for: payer.id, in: village)!
        precondition(withdrawal.choices.contains(.postpone))
        try negotiate(ledger, donor: payer, menu: withdrawal, village: village)
        precondition(withdrawal.choices.contains(.withdraw))
        ledger.record(.withdraw, for: payer, issue: withdrawal, at: village.elapsed, source: "Neighbours")
        precondition(ledger.projects[0].suppliers.isEmpty && ledger.projects[0].supporters == [PlacePerson(author)])
        precondition(ledger.projects[0].revision > pledge.revision && ledger.valid(in: village))
        var invalid = ledger
        invalid.projects[0].supporters.append(PlacePerson(author))
        precondition(!invalid.valid(in: village))
        invalid = ledger
        invalid.projects[0].status = .completed
        precondition(!invalid.valid(in: village))
        var protected = village.homes
        for i in protected.accounts.indices { protected.accounts[i].coins = protected.accounts[i].need + 2 }
        for resident in village.lineage.people {
            precondition(CollectiveLedger.purse(resident.id, homes: protected, post: village.post) == nil)
        }
        print("Proposals, duplicate refusal, withdrawal without charge, corrupt votes and protected purses passed")
    }

    static func negotiate(_ proposal: CollectiveLedger, donor: Villager, menu: CollectiveIssue,
                          village: VillageState) throws {
        var ledger = proposal, town = village
        ledger.record(.postpone, for: donor, issue: menu, at: town.elapsed, source: "Neighbours")
        let stored = try JSONEncoder().encode(ledger)
        ledger = try JSONDecoder().decode(CollectiveLedger.self, from: stored)
        precondition(ledger.valid(in: town) && !ledger.projects[0].ready)
        town.advance(half, streets: all)
        let leader = town.lineage.person(menu.partner)!
        let reply = ledger.issue(for: leader.id, in: town)!
        precondition(reply.choices == [.agree, .decline, .wait] && reply.partner == donor.id)
        let expiry = village.elapsed + SocialLedger.day
        precondition(reply.admissible(at: expiry - 1))
        precondition(!reply.admissible(at: expiry) && !reply.admissible(at: expiry + 1))
        var past = town
        past.advance(expiry - past.elapsed, streets: all)
        precondition(ledger.issue(for: leader.id, in: past)?.choices.contains(.agree) != true)
        var approved = ledger, declined = ledger
        approved.record(.agree, for: leader, issue: reply, at: town.elapsed, source: "Neighbours")
        declined.record(.decline, for: leader, issue: reply, at: town.elapsed, source: "Neighbours")
        precondition(approved.projects[0].earliestDay == 3 && approved.projects[0].request == nil)
        precondition(approved.projects[0].suppliers == [PlacePerson(donor)])
        precondition(declined.projects[0].suppliers.isEmpty && declined.projects[0].request == nil)
        var places = town.places, homes = town.homes
        ledger.open(village.elapsed + SocialLedger.day, life: town.life, town: town.neighbourhood,
                    places: &places, homes: &homes, post: town.post)
        precondition(ledger.projects[0].request == nil && ledger.projects[0].suppliers.isEmpty && homes == town.homes)
        print("Opposition, delayed order, agreement, decline and unanswered request passed")
    }

    static func fallback(seed: UInt64, days: Int, changing: Bool) throws {
        var village = VillageState(seed: seed, streets: all)
        village.useStage20Policy()
        village.setPace(.generations)
        var other = village
        var peak = 0, attempts = 0, shifts = 0, approved = 0, gatherings = 0, finished = 0, repaired = 0
        var competitors = 0, failed = 0, charged = Set<Int>(), previous = [Int: Int]()
        var streets = Set<Visit>()
        for day in 0..<days {
            let layout = changing ? District(rawValue: [0,1,2,3,5,6,7][day % 7]) : all
            let receipts = other.advance(48 * half, streets: layout)
            var rows = [Receipt]()
            for _ in 0..<48 {
                let prior = village
                rows += village.advance(half, streets: layout)
                let tick = village.elapsed, c = village.collective
                precondition(village.valid, "Invalid at \(tick) collective \(c.valid(in: village))")
                precondition(c.events.count <= CollectiveLedger.history && c.projects.count <= CollectiveLedger.capacity)
                if let call = c.call, call.start == tick {
                    precondition(layout.visible.contains(call.street))
                    precondition(village.familyScene.first?.gathering == call)
                    precondition(village.post.call == nil && village.stories.current == nil && village.places.call == nil)
                    precondition(!call.cast.contains(village.neighbourhood.production?.worker ?? -1))
                    precondition((7...17).contains(village.date.hour))
                    gatherings += 1
                    streets.insert(call.street)
                }
                if c.projects.filter({ $0.status == .debating }).count >= 2 { competitors += 1 }
                for item in c.projects where item.updated == tick {
                    if item.opened == tick { attempts += 1 }
                    if item.authorised == tick {
                        precondition(charged.insert(item.id).inserted && item.ready && item.inspected! < tick)
                        precondition(VillageDate(ticks: item.opened).day < village.date.day)
                        let cost = item.repair ? 1 : 2
                        precondition(item.contributors.count == cost && village.homes.fund == prior.homes.fund + cost)
                        for payer in item.contributors {
                            let original = prior.homes.account(for: payer.id)!
                            let purse = village.homes.account(for: payer.id)!
                            precondition(purse.coins == original.coins - 1 && purse.coins >= purse.need + 2)
                        }
                        try denyUnderfunded(item, before: prior, after: village)
                        approved += 1
                    }
                    if let earlier = prior.collective.projects.first(where: { $0.id == item.id }),
                       earlier.shifts != item.shifts {
                        precondition(item.shifts == earlier.shifts + 1)
                        precondition((previous[item.id] ?? 0) < village.date.day)
                        previous[item.id] = village.date.day
                        precondition(village.places.call?.kind == item.kind)
                        precondition(village.life.appointment?.cast == item.workers.map(\.id))
                        shifts += 1
                    }
                    if item.status == .failed { failed += 1 }
                    if item.status == .completed {
                        precondition(charged.contains(item.id))
                        if item.repair { repaired += 1 } else { finished += 1 }
                    }
                }
                if c.call != nil || c.projects.contains(where: { $0.updated == tick }) {
                    if day < 8 || tick.isMultiple(of: 17 * half) {
                        let saved = try JSONEncoder().encode(village)
                        peak = max(saved.count, peak)
                        village = try JSONDecoder().decode(VillageState.self, from: saved)
                        precondition(village.valid)
                    }
                }
            }
            precondition(receipts == rows && village == other, "Split/reloaded replay diverged on \(day)")
        }
        print("Seed", seed, "days", days, "proposals", attempts, "competing intervals", competitors,
              "inspections", gatherings, "charged", approved, "shifts", shifts, "built", finished,
              "repairs", repaired, "closed", failed, "streets", streets.count, "peak sampled bytes", peak)
        precondition(competitors > 0 && gatherings > 0 && finished > 0 && repaired > 0)
        precondition(peak < VillageState.byteLimit && streets.count >= 2)
    }

    /// Reopen the same order with a short purse. Another plan may win
    /// the cart, but neither household can be charged for this proposal.
    static func denyUnderfunded(_ item: CollectiveProject, before: VillageState, after: VillageState) throws {
        var ledger = before.collective, places = before.places, homes = before.homes
        let payer = item.suppliers[0].id
        let index = homes.index(payer)!
        homes.accounts[index].coins = homes.accounts[index].need + 2
        let reserve = homes.accounts[index].coins
        ledger.open(after.elapsed, life: after.life, town: after.neighbourhood, places: &places,
                    homes: &homes, post: after.post)
        let candidate = ledger.projects.first { $0.id == item.id }!
        precondition(homes.accounts[index].coins == reserve && candidate.suppliers.isEmpty && candidate.authorised == nil)
    }
}
