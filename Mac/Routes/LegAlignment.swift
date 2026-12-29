import Foundation

extension RetargetedStep {
    /// Holding the sole fixed can move the top of a borrowed thigh away
    /// from its hip. Turn about the shoe anchor, only as far as required
    /// to tuck that join back under the coat. Never move a footprint.
    static func align(_ shoes: [Pose], with steps: [Self], side: KeyPath<Self, Leg>) -> [Pose] {
        let limit: CGFloat = 0.16
        let rate: CGFloat = 0.03
        var angles = shoes.indices.map { i -> CGFloat in
            let step = steps[i]
            let source = step[keyPath: side].pose
            let target = shoes[i]
            let x = step.torso.x
            let y = step.torso.y + step.body.height * 5 / 160
            let ax = x - source.x
            let ay = y - source.y
            let bx = x - target.x
            let by = y - target.y
            let angle = atan2(ax * by - ay * bx, ax * bx + ay * by)
            let bound = min(limit, rate * CGFloat(min(i, shoes.count - 1 - i)))
            return min(bound, max(-bound, angle))
        }
        // Limit the change in screen space before the shoe can flip.
        for i in angles.indices.dropFirst() {
            angles[i] = min(angles[i - 1] + rate, max(angles[i - 1] - rate, angles[i]))
        }
        return zip(shoes, angles).map { p, angle in
            Pose(
                x: p.x, y: p.y, size: p.size, facing: p.facing, cell: p.cell, rest: p.rest,
                restX: p.restX, restY: p.restY, angle: angle * p.facing)
        }
    }
}
