import Foundation

/// Reuse the torso, hair and head as a single articulated pose. Keep the legs
/// independent so the supporting shoe stays on one stone after reprojection.
struct RetargetedStep {
    typealias Pose = Delivery.Pose
    let depth: StreetDepth
    let body: VillageMap.Anchor
    let facing: CGFloat
    var torso, hair, head: Pose
    let left, right: Leg

    struct Leg {
        let contact: CGPoint
        let pose: Pose
    }

    init(_ f: Delivery.Frame, at point: VillageMap.Anchor, span: WalkSpan, upper: Delivery.Frame? = nil) {
        let legSign: CGFloat = span.mirrored ? -1 : 1
        let bodySign: CGFloat = upper == nil ? legSign : 1
        depth = span.depth
        body = point
        let look = upper ?? f
        facing = look.facing * bodySign
        func move(_ p: Pose, from anchor: Delivery.Frame, sign: CGFloat) -> Pose {
            let ratio = point.height / anchor.size
            func x(_ value: CGFloat) -> CGFloat { point.x + sign * ratio * (value - anchor.x) }
            func y(_ value: CGFloat) -> CGFloat { point.y + ratio * (value - anchor.y) }
            return Pose(
                x: x(p.x), y: y(p.y), size: p.size * ratio, facing: p.facing * sign, cell: p.cell,
                rest: p.rest, restX: p.restX.map(x), restY: p.restY.map(y), angle: p.angle)
        }
        func leg(_ p: Pose) -> Leg {
            Leg(contact: CGPoint(x: p.x, y: p.y), pose: move(p, from: f, sign: legSign))
        }
        torso = move(look.torso, from: look, sign: bodySign)
        head = move(look.head, from: look, sign: bodySign)
        hair = move(look.hair, from: look, sign: bodySign)
        left = leg(f.facing * legSign < 0 ? f.near : f.far)
        right = leg(f.facing * legSign < 0 ? f.far : f.near)
    }

    static func planted(_ steps: [Self]) -> [StreetPose] {
        let left = align(stabilise(steps.map(\.left)), with: steps, side: \.left)
        let right = align(stabilise(steps.map(\.right)), with: steps, side: \.right)
        return steps.enumerated().map { i, s in
            let frame = Delivery.Frame(
                x: s.body.x, y: s.body.y, size: s.body.height,
                facing: s.facing, torso: s.torso, hair: s.hair, head: s.head,
                far: s.facing < 0 ? right[i] : left[i],
                near: s.facing < 0 ? left[i] : right[i])
            return StreetPose(frame: frame, depth: s.depth)
        }
    }

    /// A run of identical foot coordinates in the original is a planted sole.
    /// Hold the transformed midpoint for that run, retaining the heel roll.
    /// Blend the correction away during flight instead of stretching a stride.
    private static func stabilise(_ legs: [Leg]) -> [Pose] {
        guard !legs.isEmpty else { return [] }
        var shoes = legs.map(\.pose)
        var index = 0
        var last = 0
        while index < legs.count {
            let start = index
            index += 1
            while index < legs.count {
                let same = legs[index].contact == legs[index - 1].contact
                // The second clip can begin with the same supporting foot
                // planted at a different donor coordinate. Join the holds.
                let holding = index + 1 < legs.count && legs[index + 1].contact == legs[index].contact
                if !same, !holding { break }
                index += 1
            }
            // Ignore short repetitions caused by rounding the 60 Hz timeline.
            guard index - start >= 5 else { continue }
            // Start and end in the original stance at a market hand-off.
            let middle = start == 0 ? 0 : (index == legs.count ? index - 1 : (start + index - 1) / 2)
            let foot = legs[middle].pose
            let prev = legs[last].pose
            let held = shoes[last]
            let next = legs[start].pose
            swing(from: last, to: start, previous: prev, next: next, held: held, foot: foot, shoes: &shoes)
            for i in start..<index { shoes[i] = placed(legs[i].pose, foot.x, foot.y, foot.size) }
            last = index - 1
        }
        let tail = legs.count - 1
        swing(
            from: last, to: tail, previous: legs[last].pose, next: legs[tail].pose,
            held: shoes[last], foot: legs[tail].pose, shoes: &shoes)
        return shoes
    }

    private static func swing(
        from last: Int, to start: Int, previous: Pose, next: Pose,
        held: Pose, foot: Pose, shoes: inout [Pose]
    ) {
        guard start > last + 1 else { return }
        for i in (last + 1)..<start {
            let u = CGFloat(i - last) / CGFloat(start - last)
            let w = u * u * (3 - 2 * u)
            let p = shoes[i]
            let x = p.x + (held.x - previous.x) * (1 - w) + (foot.x - next.x) * w
            let y = p.y + (held.y - previous.y) * (1 - w) + (foot.y - next.y) * w
            shoes[i] = placed(p, x, y, p.size)
        }
    }

    private static func placed(_ p: Pose, _ x: CGFloat, _ y: CGFloat, _ size: CGFloat) -> Pose {
        Pose(
            x: x, y: y, size: size, facing: p.facing, cell: p.cell, rest: p.rest,
            restX: p.restX, restY: p.restY, angle: p.angle)
    }
}
