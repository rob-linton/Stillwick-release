import Foundation

extension RetargetedStep {
    /// Smooth registration and pitch across a cut between independent takes.
    /// Follow the walking anchor, leaving the step curve and foot contacts alone.
    static func easeJoins(_ joins: [Int], in steps: inout [Self]) {
        let channels: [WritableKeyPath<Self, Pose>] = [\.torso, \.head, \.hair]
        for join in joins {
            let lo = max(0, join - 6)
            let hi = min(steps.count - 1, join + 6)
            guard lo + 1 < hi else { continue }
            let before = steps[lo]
            let after = steps[hi]
            for channel in channels {
                let a = before[keyPath: channel]
                let b = after[keyPath: channel]
                for i in (lo + 1)..<hi {
                    let t = CGFloat(i - lo) / CGFloat(hi - lo)
                    func blend(_ a: CGFloat, _ b: CGFloat) -> CGFloat { a + (b - a) * t }
                    let p = steps[i][keyPath: channel]
                    let anchor = steps[i].body
                    let x = anchor.x + blend(a.x - before.body.x, b.x - after.body.x)
                    let y = anchor.y + blend(a.y - before.body.y, b.y - after.body.y)
                    let angle = p.angle.map { _ in blend(a.angle ?? 0, b.angle ?? 0) }
                    steps[i][keyPath: channel] = Pose(
                        x: x, y: y, size: p.size, facing: p.facing,
                        cell: p.cell, rest: p.rest, restX: p.restX, restY: p.restY, angle: angle)
                }
            }
        }
    }
}
