struct MorningTally {
    var ranked = 0, changed = 0, peak = 0, done = 0, cancelled = 0, cargo = 0, flights = 0, rods = 0
    var actions = Set<PostAction>(), kinds = Set<AmbitionKind>(), layouts = Set<Int>()
    private var deliveries = Set<Int>(), arrivals = Set<Int>()
    mutating func resetIDs() { deliveries.removeAll(); arrivals.removeAll() }

    mutating func check(_ before: VillageState, _ after: VillageState) {
        let post = after.post
        if let call = post.call {
            precondition((6...18).contains(after.date.hour))
            actions.insert(call.action)
        }
        if let air = post.flight, air.start == after.elapsed {
            layouts.insert(after.neighbourhood.district.rawValue)
            flights += 1
            if air.cargo { cargo += 1 }
        }
        for entry in post.log.reversed() {
            if entry.tick < after.elapsed { break }
            let goal = post.goals.first { $0.id == entry.goal }!
            switch entry.step {
            case .delivered:
                precondition(before.post.flight?.letter == entry.letter && arrivals.insert(entry.letter!).inserted)
            case .finished:
                precondition(deliveries.insert(entry.goal).inserted && goal.status == .fulfilled)
                precondition(after.date.day > VillageDate(ticks: goal.start).day)
                let thread = post.letters.filter { $0.goal == goal.id }
                precondition(!thread.isEmpty && thread.allSatisfy { $0.phase == .read })
                precondition(after.life.appointment?.cast.contains(goal.owner) == true)
                if goal.kind == .tackle, after.lineage.holder(.fisher)?.id == goal.owner {
                    precondition(after.neighbourhood.market.tackle == 2)
                    rods += 1
                }
                kinds.insert(goal.kind)
                done += 1
            case .abandoned:
                precondition(goal.status == .abandoned && deliveries.insert(entry.goal).inserted)
                cancelled += 1
            default: break
            }
        }
    }

    func report() {
        print("Plans fulfilled", done, "kinds", kinds.count, "retired", cancelled, "actions", actions.count,
              "layouts", layouts.count, "flights", flights, "cargo", cargo, "rods", rods,
              "ranked", ranked, "changed by memory", changed, "peak bytes", peak)
    }
}
