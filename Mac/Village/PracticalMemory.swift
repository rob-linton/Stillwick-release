/// Generalise beyond a single episode. Two small Beta(1, 1) models learn
/// from personal attempts and visits. Halving old counts bounds influence
/// and makes room for changed circumstances across a lifetime.
struct PracticalMemory: Codable, Equatable {
    struct Record: Codable, Equatable {
        let key: Int
        var successes = 0, samples = 0
        var estimate: Double { Double(successes + 1) / Double(samples + 2) }
        enum CodingKeys: String, CodingKey { case key = "k", successes = "s", samples = "n" }
    }

    private(set) var crafts = [Record]()
    private(set) var sites = [Record]()

    private static func learn(_ key: Int, outcome: Bool, records: inout [Record]) {
        let i = records.firstIndex { $0.key == key } ?? records.count
        if i == records.count { records.append(Record(key: key)) }
        if records[i].samples == 64 {
            records[i].samples /= 2
            records[i].successes /= 2
        }
        records[i].samples += 1
        if outcome { records[i].successes += 1 }
    }

    mutating func finish(_ kind: AmbitionKind, succeeded: Bool) {
        Self.learn(AmbitionKind.allCases.firstIndex(of: kind)!, outcome: succeeded, records: &crafts)
    }

    mutating func visit(_ site: Int, together: Bool) {
        Self.learn(site, outcome: together, records: &sites)
    }

    func value(_ action: MindChoice.Opportunity, loneliness: Int) -> Double {
        if let kind = action.project, let i = AmbitionKind.allCases.firstIndex(of: kind),
           let evidence = crafts.first(where: { $0.key == i }) {
            return 0.65 * (evidence.estimate - 0.5)
        }
        if let site = action.site, let evidence = sites.first(where: { $0.key == site }) {
            return Double(loneliness) / 100 * (evidence.estimate - 0.5)
        }
        return 0
    }

    var valid: Bool {
        func check(_ records: [Record], count: Int) -> Bool {
            records.count <= count && Set(records.map(\.key)).count == records.count &&
            records.allSatisfy { (0..<count).contains($0.key) && (1...64).contains($0.samples) &&
                (0...$0.samples).contains($0.successes) }
        }
        return check(crafts, count: AmbitionKind.allCases.count) && check(sites, count: PlaceKind.allCases.count)
    }
}
