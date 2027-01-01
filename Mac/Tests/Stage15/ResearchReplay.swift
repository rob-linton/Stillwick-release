import Foundation

/// Fast time, isolated state. Each arm starts with the same people and
/// history. No app, production store, observer or simulated display.
@main enum ResearchReplay {
    enum Policy: String { case collective, individual, timed }
    static let streets = District([.market, .east])

    static func main() async throws {
        let args = CommandLine.arguments
        guard args.count == 4, let days = Int(args[1]), (1...5000).contains(days),
              let seed = UInt64(args[2]), let policy = Policy(rawValue: args[3]) else {
            print("Usage: replay DAYS SEED collective|individual|timed")
            exit(2)
        }
        var town = VillageState(seed: seed, streets: streets)
        town.setPace(.generations)
        let initial = town
        let clock = ProcessInfo.processInfo
        var measures = ResearchMeasures()
        for _ in 0..<(48 * days) {
            town.advance(NeighbourShift.midpoint, streets: streets)
            try measures.observe(town)
            if town.date.minute != 30 { continue }
            let personal = policy != .collective
            let start = clock.systemUptime
            let deadline = policy == .timed ? start + VillageForecast.budget : .infinity
            var agent = VillageAgent(town, streets: streets)
            agent.start(0, streets: streets)
            let result: VillageForecast.Result
            if let night = OutlookRequest(town) {
                result = await night.search(in: town, streets: streets, deadline: deadline,
                                            limit: policy == .timed ? VillageForecast.maximum : 12)!
                precondition(agent.accept(night, mask: result.label))
                measures.nights += 1
            } else if let menu = VillageDecision(town) {
                let (label, visit) = menu.decide(VillageDecision.teaRank)
                guard let label else { continue }
                let original = VillageForecast.Result(label: label, visit: visit, futures: 0)
                // A paired trial gives all actions the same later policy.
                // Only the full-power trial samples to the regular deadline.
                let limit = policy == .timed ? VillageForecast.maximum : menu.alternatives(visit: visit).count
                result = await VillageForecast.search(menu, in: town, streets: streets, original: original,
                                                       deadline: deadline, limit: limit, personal: personal)!
                precondition(menu.apply(to: &agent, label: result.label, visit: result.visit))
                measures.decisions += 1
                if result.label != label || result.visit != visit { measures.revised += 1 }
            } else { continue }
            let seconds = clock.systemUptime - start
            if policy == .timed {
                print("Day", town.date.day, "hour", town.date.hour, result.futures, "paths in", seconds, "s")
                fflush(stdout)
                measures.timings.append(seconds)
            }
            measures.paths += result.futures
            town = agent.state
            precondition(town.valid)
        }
        measures.report(initial, town, policy: policy.rawValue)
    }
}
