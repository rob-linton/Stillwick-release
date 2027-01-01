import Foundation

/// Run only against fresh simulated villages.
@main enum InquiryTests {
    static let all = District(StreetPanel.allCases)
    static let half = NeighbourShift.midpoint

    static func main() throws {
        try branches()
        try cognition()
        try replay(seed: 71, days: 120, changing: false)
        try replay(seed: 142, days: CommandLine.arguments.contains("--long") ? 500 : 60, changing: true)
    }

    static func replay(seed: UInt64, days: Int, changing: Bool) throws {
        var village = VillageState(seed: seed, streets: all)
        village.setPace(.generations)
        var other = village
        var peak = 0, kinds = [String: Int](), selected = [String: Int]()
        for day in 0..<days {
            let layout = changing ? District(rawValue: [0,1,2,3,5,6,7][day % 7]) : all
            let receipts = other.advance(48 * half, streets: layout)
            var rows = [Receipt]()
            for _ in 0..<48 {
                rows += village.advance(half, streets: layout)
                let tick = village.elapsed, c = village.council
                if !village.valid {
                    print("Invalid", seed, day, tick, "council", c.valid(in: village), "assembly", c.validAssembly(in: village),
                          "inquiries", c.inquiries?.valid(in: c, state: village) as Any,
                          "file", c.inquiries?.active as Any, "recent", c.inquiries?.events.suffix(4) as Any)
                    exit(1)
                }
                guard let ledger = c.inquiries else { fatalError("Missing ledger") }
                if let last = c.events.last, last.tick == tick, let choice = last.choice, choice.isInquiry {
                    selected[choice.rawValue, default: 0] += 1
                }
                if let event = ledger.events.last, event.tick == tick {
                    kinds[event.kind.rawValue, default: 0] += 1
                    peak = max(try JSONEncoder().encode(ledger).count, peak)
                    if day < 16 || day.isMultiple(of: 11) {
                        let saved = try JSONEncoder().encode(village)
                        village = try JSONDecoder().decode(VillageState.self, from: saved)
                        precondition(village.valid)
                    }
                }
            }
            precondition(receipts == rows && village == other, "Split or resumed replay diverged on \(day)")
        }
        let votes = village.council.inquiries!.expertise.reduce(0) { $0 + $1.total }
        print("Seed", seed, "days", days, "peak ledger", peak, "retained votes", votes,
              "kinds", kinds, "choices", selected)
        fflush(stdout)
        precondition(peak > 0 && peak < 26 * 1024 && votes > 0)
        if days >= 120 {
            precondition(InquiryEvent.Kind.allCases.allSatisfy { kinds[$0.rawValue, default: 0] > 0 })
        }
    }
}
