/// A resident estimates the value of making a start today, relative to
/// keeping this season free to rebuild a reserve. Future actions use the
/// better policy in each possible state. No simulated step enters a ledger.
struct MindStrategy {
    struct Value {
        let pursue, deferWork: Double
        var advantage: Double { pursue - deferWork }
    }

    let aim: MindAim
    let priority: Double
    let cooperation: Double
    let caution: Double
    static let seasons = 4

    /// Five progress milestones, each with or without a cushion for a
    /// difficult season. Rows alternate by reserve state. Linear interpolation
    /// preserves small gains in the saved 0...100 progress measurement.
    private struct Values {
        var entries = [Double](repeating: 0, count: 10)

        func expected(_ milestone: Int, _ reserve: Double) -> Double {
            let i = milestone * 2
            return entries[i] + reserve * (entries[i+1] - entries[i])
        }
    }

    func project(day: Int, progress: Int, reserve: Double, cost: Double) -> Value {
        var values = Values()
        for i in values.entries.indices {
            let milestone = i / 2
            // Credit unfinished work at a discount to actual completion.
            values.entries[i] = priority * (milestone == 4 ? 1 : Double(milestone) / 8)
        }
        // Fold three later seasonal opportunities into the present one.
        // A single policy table has only 3 × 8 nonterminal entries.
        for offset in (1..<Self.seasons).reversed() {
            let season = VillageSeason(day: day + offset * 90)
            let future = values
            for i in 0..<8 {
                let v = options(i / 2, Double(i % 2), season: season, cost: 0, future: future)
                values.entries[i] = max(v.pursue, v.deferWork)
            }
        }
        let position = Double(min(100, max(0, progress))) / 25
        let index = min(3, Int(position))
        let weight = position - Double(index)
        let current = VillageSeason(day: day)
        let a = options(index, reserve, season: current, cost: cost, future: values)
        let b = options(index + 1, reserve, season: current, cost: cost, future: values)
        return Value(pursue: a.pursue + weight * (b.pursue - a.pursue),
                     deferWork: a.deferWork + weight * (b.deferWork - a.deferWork))
    }

    private func options(_ step: Int, _ reserve: Double, season: VillageSeason,
                         cost: Double, future: Values) -> Value {
        guard step < 4 else { return Value(pursue: priority, deferWork: priority) }
        // Season affects exposure to shortages and the chance of restocking.
        // These are planning priors, independent of actual harvest outcomes.
        let risk: Double
        switch season {
        case .spring: risk = 0.18
        case .summer: risk = 0.12
        case .autumn: risk = 0.06
        case .winter: risk = 0.40
        }
        let exposed = 1 - reserve * (1 - cost)
        let success = (0.20 + 0.75 * cooperation) * (1 - risk * exposed)
        let protected = aim == .provide ? 1 - risk : (1 - exposed) * (1 - risk)
        let restocked = reserve + (1 - reserve) * (1 - risk)
        let stalled = future.expected(step, protected)
        let advanced = future.expected(step + 1, protected)
        let effort = risk * exposed * caution * (aim == .provide ? 0.10 : 0.55)
        return Value(pursue: 0.90 * (stalled + success * (advanced - stalled)) - effort,
                     deferWork: 0.90 * future.expected(step, restocked))
    }
}
