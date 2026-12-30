import Foundation

/// Accelerated experiment. Both arms start with the same value and can
/// diverge after a changed decision. No host, store, idle gate or live clock.
@main enum ForecastReplay {
    static let streets = District([.market, .east])

    static func main() async throws {
        let args = CommandLine.arguments
        guard (2...3).contains(args.count), let days = Int(args[1]), (1...365).contains(days) else {
            print("Usage: replay DAYS [snapshot.json]")
            return
        }
        var town = VillageState(seed: 71, streets: streets)
        if args.count == 3 {
            let data = try Data(contentsOf: URL(fileURLWithPath: args[2]))
            town = try JSONDecoder().decode(VillageState.self, from: data)
        }
        precondition(town.valid)
        town.setPace(.generations)
        await run(town, days: days, planning: false)
        await run(town, days: days, planning: true)
    }

    static func run(_ initial: VillageState, days: Int, planning: Bool) async {
        let clock = ProcessInfo.processInfo
        var town = initial
        var elapsed = [Double](), changes = 0, paths = 0, gap = 0
        var scenes = [String: Int]()
        for _ in 0..<(48 * days) {
            let half = NeighbourShift.midpoint
            town.advance(half - town.elapsed % half, streets: streets)
            if town.date.hour == 19 && town.date.minute == 30 {
                gap += town.homes.accounts.reduce(0) { $0 + max(0, $1.members.count - $1.portions) }
            }
            if let story = town.stories.history.last, story.tick == town.elapsed {
                scenes[story.kind.rawValue, default: 0] += 1
            }
            guard let menu = VillageDecision(town) else { continue }
            let start = clock.systemUptime
            let (label, visit) = menu.decide(VillageDecision.teaRank)
            guard let label else { continue }
            let first = VillageForecast.Result(label: label, visit: visit, futures: 0)
            var result = first
            if planning {
                result = await VillageForecast.search(menu, in: town, streets: streets, original: first,
                                                      deadline: start + VillageForecast.budget)!
            }
            elapsed.append(1000 * (clock.systemUptime - start))
            paths += result.futures
            if result.label != label || result.visit != visit {
                changes += 1
                if case .neighbours(let request) = menu {
                    print("Day", town.date.day, "at", town.date.hour, "changed",
                          request.plan.options[label].kind.rawValue, "to", request.plan.options[result.label].kind.rawValue)
                }
            }
            var agent = VillageAgent(town, streets: streets)
            agent.start(0, streets: streets)
            precondition(menu.apply(to: &agent, label: result.label, visit: result.visit))
            town = agent.state
            precondition(town.valid)
        }
        elapsed.sort()
        print(planning ? "Planning" : "Direct ranking", days, "days,", elapsed.count, "choices,", paths,
              "futures,", changes, "changed,", town.homes.relief - initial.homes.relief, "relief,", gap, "evening gap")
        if !elapsed.isEmpty {
            let median = (elapsed[(elapsed.count - 1) / 2] + elapsed[elapsed.count / 2]) / 2
            print("Median ms", median, "p95 ms", elapsed[(elapsed.count * 95 - 1) / 100])
        }
        print(scenes.keys.sorted().map { "\($0) \(scenes[$0]!)" }.joined(separator: ", "))
    }
}
