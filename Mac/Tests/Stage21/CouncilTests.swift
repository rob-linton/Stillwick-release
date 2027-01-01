import Foundation

/// Historical policy comparisons never open the installed village.
@main enum CouncilTests {
    static let all = District(StreetPanel.allCases)
    static let half = NeighbourShift.midpoint

    static func main() throws {
        try protections()
        funds()
        try replay(seed: 71, days: 36, changing: false)
        try replay(seed: 142, days: CommandLine.arguments.contains("--long") ? 500 : 32, changing: true)
    }

    static func replay(seed: UInt64, days: Int, changing: Bool) throws {
        var village = VillageState(seed: seed, streets: all)
        village.useStage21Policy()
        village.setPace(.generations)
        var other = village
        var peak = 0, replies = 0, elections = 0, trials = 0, reviews = 0, switches = 0, handovers = 0
        var effective = 0, refunds = 0, recalls = 0, declined = 0, failures = 0, repeals = 0
        var rules = Set<CouncilPolicy>()
        for day in 0..<days {
            let layout = changing ? District(rawValue: [0,1,2,3,5,6,7][day % 7]) : all
            let receipts = other.advance(48 * half, streets: layout)
            var rows = [Receipt]()
            for _ in 0..<48 {
                let prior = village
                rows += village.advance(half, streets: layout)
                let tick = village.elapsed, c = village.council
                if !village.valid {
                    print("Invalid", seed, day, tick, "council", c.valid(in: village), "assembly", c.validAssembly(in: village),
                          "collective", village.collective.valid(in: village), "seats", c.seats, "motion", c.motion as Any)
                    exit(1)
                }
                precondition(c.seats.count <= 3 && c.events.count <= 48 && c.history.count <= 12 && c.reviews.count <= 8)
                for event in c.events where event.tick == tick {
                    if event.choice != nil { replies += 1 }
                    if event.choice == .decline { declined += 1 }
                    if event.kind == .election { elections += 1 }
                    if event.kind == .succession { handovers += 1 }
                    if event.kind == .enacted, let rule = event.policy {
                        if c.policy == rule { trials += 1; rules.insert(rule) }
                        else { repeals += 1 }
                    }
                    if event.kind == .departure && event.action.contains("recall") { recalls += 1 }
                    if event.kind == .review {
                        reviews += 1
                        if c.reviews.last?.success != true { failures += 1 }
                    }
                    if event.changed {
                        switches += 1
                        precondition(event.kind == .argument)
                        let previous = prior.council.motion!
                        let now = c.motion!
                        precondition(previous.supporters.contains(event.actor) != now.supporters.contains(event.actor) &&
                            previous.opponents.contains(event.actor) != now.opponents.contains(event.actor))
                    }
                }
                if village.collective.projects.contains(where: { $0.authorised == tick && $0.reimbursed == true }) {
                    precondition(c.policy == .reserve && village.homes.fund == prior.homes.fund)
                    refunds += 1
                }
                if c.policy != nil && tick.isMultiple(of: 2 * half) {
                    var ledger = prior.collective, homes = prior.homes, places = prior.places
                    ledger.open(tick, life: village.life, town: village.neighbourhood, places: &places,
                                homes: &homes, post: village.post)
                    if ledger.projects.first(where: { $0.authorised == tick })?.id !=
                        village.collective.projects.first(where: { $0.authorised == tick })?.id { effective += 1 }
                }
                if c.lastTurn == tick && (day < 4 || tick.isMultiple(of: 11 * half)) {
                    let saved = try JSONEncoder().encode(village)
                    peak = max(saved.count, peak)
                    village = try JSONDecoder().decode(VillageState.self, from: saved)
                    precondition(village.valid)
                }
            }
            precondition(receipts == rows && village == other, "Split/reloaded replay diverged on \(day)")
        }
        print("Seed", seed, "days", days, "choices", replies, "elections", elections, "terms", trials,
              "reviews", reviews, "missed", failures, "switches", switches, "handovers", handovers, "recalls", recalls,
              "declined", declined, "repeals", repeals, "order differences", effective, "refunds", refunds,
              "peak bytes", peak, "rules", rules.map(\.rawValue).sorted())
        fflush(stdout)
        precondition(elections > 0 && trials > 0 && reviews > 0 && peak < VillageState.byteLimit)
    }
}
