import Foundation
import Metal

/// Opt-in physical GPU trial. Compare exactly the same legal options,
/// deterministic personal scores and full CPU round with and without Metal.
@main enum MetalStrategyTests {
    static func main() throws {
        guard let device = MTLCreateSystemDefaultDevice(), device.supportsFamily(.apple7) else {
            print("Skipping the option test on a host without Apple GPU family 7")
            return
        }
        guard let worker = MetalStrategy() else {
            _ = try device.makeLibrary(source: MetalStrategyKernel.source, options: nil)
            preconditionFailure("No option pipeline on a supported GPU")
        }
        let clock = ProcessInfo.processInfo
        let streets = District(StreetPanel.allCases)
        var town = VillageState(seed: 71, streets: streets)
        town.setPace(.generations)
        var elapsed = [Int](), wall = [Double](), maximumError = 0.0
        var changed = 0, paths = 0, identical = 0, replayed = 0
        var costly = 0, uncertain = 0, continued = 0
        var hours = Set<Int>(), seasons = Set<VillageSeason>()
        for _ in 0..<(30 * 48) {
            town.advance(NeighbourShift.midpoint, streets: streets)
            guard let menu = VillageDecision(town) else { continue }
            let (label, visit) = menu.decide(VillageDecision.teaRank)
            guard let label else { continue }
            let original = VillageForecast.Result(label: label, visit: visit, futures: 0)
            let width = menu.alternatives(visit: visit).count
            let plan = VillageForecast(menu, in: town, streets: streets, original: original, limit: width)!
            let initial = town
            guard let batch = MetalStrategyBatch(plan) else {
                let offers = plan.choices.flatMap { MindChoice.opportunities(menu, $0, in: town) }
                let inputs = offers.map { MetalStrategyInput($0, in: town)! }
                precondition(!inputs.isEmpty && inputs.allSatisfy { $0 == inputs[0] })
                precondition(worker.assess(plan) == nil)
                identical += 1
                continue
            }
            for (i, choice) in plan.choices.enumerated() {
                let offers = MindChoice.opportunities(menu, choice, in: town)
                precondition(batch.mapping[i].count == (choice.visit == nil ? 1 : 2))
                for (j, offer) in offers.enumerated() {
                    let row = batch.rows[batch.mapping[i][j]]
                    precondition(row == MetalStrategyInput(offer, in: town)!)
                    precondition((row.terms.x > 0) == (offer.portion || offer.price > 0))
                    if row.terms.x > 0 { costly += 1 }
                    if row.factors.y > 0 { uncertain += 1 }
                    if row.terms.z > 0 { continued += 1 }
                }
            }
            let start = clock.systemUptime
            let result = worker.assess(plan)!
            wall.append((clock.systemUptime - start) * 1_000_000)
            elapsed.append(result.microseconds)
            precondition(result.paths == batch.rows.count * 2 * MetalStrategy.pairs && result.microseconds > 0)
            paths += result.paths
            let adjustments = result.adjustments
            precondition(adjustments.count == width && adjustments.allSatisfy { abs($0) <= 0.5 })
            let firstHour = hours.insert(town.date.hour).inserted
            let firstSeason = seasons.insert(town.season).inserted
            if firstHour || firstSeason {
                replayed += result.paths
                let expected = batch.adjustments(batch.rows.map { CPUOption.value($0, batch.context) })
                for i in expected.indices { maximumError = max(maximumError, abs(expected[i] - adjustments[i])) }
                precondition(maximumError < 0.0002)
                precondition(worker.assess(plan)?.adjustments == adjustments)
            }
            let pass = plan.round(0) { true }!
            let a = plan.resolve([pass])!, b = plan.resolve([pass], adjustments: adjustments)!
            if a.label != b.label || a.visit != b.visit {
                print("Changed", town.lineage.day, town.date.hour, a, "to", b)
                changed += 1
            }
            precondition(town == initial)
        }
        elapsed.sort()
        wall.sort()
        let n = elapsed.count
        print(device.name, "hours", hours.sorted(), "seasons", seasons.count, "maximum error", maximumError)
        precondition(costly > 0 && uncertain > 0 && continued > 0)
        print("Replayed", replayed, "paths", "costly", costly, "uncertain", uncertain, "continued", continued)
        print("Changed", changed, "of", n, "menus, skipped", identical, "paths", paths)
        print("GPU µs p50/p95/max", elapsed[n/2], elapsed[n*95/100], elapsed[n-1],
              "wall µs p50/p95", wall[n/2], wall[n*95/100])
        precondition(changed > 0 && changed < n && seasons.count == 4 && hours == [5, 6, 9, 11, 14, 17, 18])
    }
}

/// Independent double-precision replay of the matched draws and continuation policy.
private enum CPUOption {
    static let risks = [0.18, 0.12, 0.06, 0.40]

    static func value(_ input: MetalStrategyInput, _ context: SIMD2<UInt32>) -> Double {
        var completed = 0, exposed = 0
        let f = input.factors, terms = input.terms
        let provision = terms.w > 0
        let caution = Double(terms.y)
        for path in 0..<MetalStrategy.pairs {
            var counter = (context.x &+ UInt32(path)) &* 16
            func random() -> Double {
                defer { counter &+= 1 }
                let n = counter &* 747796405 &+ 2891336453
                let value = ((n >> ((n >> 28) + 4)) ^ n) &* 277803737
                return Double(((value >> 22) ^ value) >> 8) / 16777216
            }
            let chance = 0.20 + 0.75 * (Double(f.x) + Double(f.y) * (2 * random() - 1))
            let position = Int(Double(terms.z) + random())
            let protected = random() < Double(f.z)
            let spent = random() < Double(terms.x)
            var decisions = [Bool](repeating: false, count: 32)
            var table = (0..<10).map { Double(f.w) * ($0 >= 8 ? 1 : Double($0 / 2) / 8) }
            for t in (1..<4).reversed() {
                let loss = risks[(Int(context.y) + t) % 4]
                let previous = table
                func value(_ level: Int, _ reserve: Double) -> Double {
                    previous[level * 2] * (1 - reserve) + previous[level * 2 + 1] * reserve
                }
                for i in 0..<8 {
                    let full = i % 2 == 1, exposure = full ? 0 : loss
                    let reserve = (full || provision) ? 1 - loss : 0
                    let success = chance * (1 - exposure)
                    let benefit = (1 - success) * value(i / 2, reserve) + success * value(i / 2 + 1, reserve)
                    let pursue = 0.90 * benefit - exposure * caution * (provision ? 0.10 : 0.55)
                    let wait = 0.90 * value(i / 2, 1 - exposure)
                    table[i] = max(pursue, wait)
                    decisions[t * 8 + i] = pursue >= wait
                }
            }
            let shocks = (0..<4).map { _ in (random(), random()) }
            for sign in [1, -1] {
                var steps = position
                var safe = protected && !(sign == 1 && steps < 4 && spent)
                var short = false
                for (t, shock) in shocks.enumerated() {
                    let risk = risks[(Int(context.y) + t) % 4]
                    let pursue = steps < 4 && (t == 0 ? sign == 1 : decisions[t * 8 + steps * 2 + (safe ? 1 : 0)])
                    if pursue {
                        if shock.0 < chance * (safe ? 1 : 1 - risk) { steps += 1 }
                        safe = (safe || provision) && shock.1 < 1 - risk
                    } else {
                        safe = safe || shock.1 < 1 - risk
                    }
                    short = short || !safe
                }
                if steps == 4 { completed += sign }
                if short { exposed += sign }
            }
        }
        let gain = Double(completed) / Double(MetalStrategy.pairs)
        let risk = Double(exposed) / Double(MetalStrategy.pairs)
        return 0.65 * Double(f.w) * gain - 0.35 * Double(terms.y) * risk
    }
}
