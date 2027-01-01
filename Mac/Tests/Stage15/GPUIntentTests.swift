import Foundation
import Metal

/// An opt-in hardware test. Replay identical random worlds with an
/// independent double-precision CPU policy, outside the production worker.
@main enum GPUIntentTests {
    static func main() throws {
        guard let device = MTLCreateSystemDefaultDevice(), device.supportsFamily(.apple7) else {
            print("Skipping the on-device Metal trial on this host")
            return
        }
        let clock = ProcessInfo.processInfo, start = clock.systemUptime
        guard let worker = GPUIntentions() else {
            _ = try device.makeLibrary(source: GPUIntentKernel.source, options: nil)
            preconditionFailure("No intention pipeline on a supported GPU")
        }
        print(device.name, "initialisation ms", (clock.systemUptime - start) * 1000)
        let streets = District(StreetPanel.allCases)
        var town = VillageState(seed: 71, streets: streets)
        town.setPace(.generations)
        precondition(worker.estimate(town, batch: -1) == nil && worker.estimate(town, batch: 30) == nil)
        var elapsed = [Int](), wall = [Double](), targeted = 0
        var seasons = Set<VillageSeason>()
        for day in 0..<16 {
            if day > 0 { town.advance(48 * NeighbourShift.midpoint, streets: streets) }
            seasons.insert(town.season)
            let initial = town
            let inputs = town.minds.residents.compactMap { GPUIntentInput($0, in: town) }
            targeted += inputs.filter { $0.factors.y > 0 }.count
            var counts = Set<Int>()
            for batch in [0, 1, 7, 29] {
                let submitted = clock.systemUptime
                let result = worker.estimate(town, batch: batch)!
                wall.append((clock.systemUptime - submitted) * 1_000_000)
                elapsed.append(result.microseconds)
                precondition(result.samples == inputs.count * GPUIntentions.paths && result.microseconds > 0)
                counts.insert(result.successes)
                if batch == 0 {
                    let seed = GPUIntentions.seed(town, batch: batch)
                    let expected = inputs.reduce(0) { $0 + CPUIntent.count($1, seed: seed) }
                    print("Season", town.season, "paths", result.samples, "Metal", result.successes, "CPU", expected)
                    precondition(abs(result.successes - expected) <= 2)
                    precondition(worker.estimate(town, batch: batch)?.successes == result.successes)
                }
            }
            precondition(counts.count > 1 && town == initial)
        }
        precondition(targeted > 0 && seasons.count == 4)
        elapsed.sort()
        wall.sort()
        print("Sampled partners", targeted, "GPU µs p50/p95/max", elapsed[31], elapsed[60], elapsed[63],
              "wall µs p50/p95", wall[31], wall[60])
    }
}

private enum CPUIntent {
    static let risks = [0.18, 0.12, 0.06, 0.40]

    static func count(_ input: GPUIntentInput, seed: UInt32) -> Int {
        var completed = 0
        let f = input.factors, flags = input.flags
        let provision = flags.w & 1 != 0
        let caution = Double(flags.z) / 100
        for path in 0..<GPUIntentions.paths {
            var counter = (seed &+ UInt32(path) &+ ((flags.w >> 1) &* 0x9e3779b9)) &* 16
            func random() -> Double {
                defer { counter &+= 1 }
                let n = counter &* 747796405 &+ 2891336453
                let value = ((n >> ((n >> 28) + 4)) ^ n) &* 277803737
                return Double(((value >> 22) ^ value) >> 8) / 16777216
            }
            let chance = 0.20 + 0.75 * (Double(f.x) + Double(f.y) * (2 * random() - 1))
            var steps = Int(flags.y)
            var safe = random() < Double(f.z)
            var decisions = [Bool](repeating: false, count: 32)
            var table = (0..<10).map { Double(f.w) * ($0 >= 8 ? 1 : Double($0 / 2) / 8) }
            for t in (0..<4).reversed() {
                let loss = risks[(Int(flags.x) + t) % 4]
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
            for t in 0..<4 {
                if steps == 4 { break }
                let risk = risks[(Int(flags.x) + t) % 4]
                let pursue = decisions[t * 8 + steps * 2 + (safe ? 1 : 0)]
                let progress = random(), reserve = random()
                if pursue {
                    if progress < chance * (safe ? 1 : 1 - risk) { steps += 1 }
                    safe = (safe || provision) && reserve < 1 - risk
                } else {
                    safe = safe || reserve < 1 - risk
                }
            }
            if steps == 4 { completed += 1 }
        }
        return completed
    }
}
