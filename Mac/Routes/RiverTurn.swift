import Foundation

/// The short walk home rounds the river corner on the same paving as the
/// long route. The head turns first, the body follows on the smithy arc,
/// then both feet make contact at the matching beat of the bakery walk.
enum RiverTurn {
    typealias Frame = Delivery.Frame
    typealias Pose = Delivery.Pose
    typealias Anchor = VillageMap.Anchor

    static func frames(_ route: Delivery) -> [Frame] {
        let f = route.frames
        let origin = f[1492]
        let start = Anchor(.market, origin.x, origin.y, origin.size)
        let apex = Anchor(.market, 764, 801, 146)
        let join = 3530
        let end = Anchor(.market, f[join].x, f[join].y, f[join].size)
        let after = f[join + 1]
        let arc = WalkSpan(.bakery, 697...796, end)
        let lead = 20
        let crest = 74
        let length = join - 3390
        var steps = [RetargetedStep]()
        for i in 0..<length {
            if i < lead {
                // A short look from -35° to -16° in the empty-basket views.
                // Use the standing cells so neither foot begins its step early.
                let view = f[1857 + 135 * i / lead]
                let frame = i == 0 ? origin : glance(from: origin, to: view)
                steps.append(RetargetedStep(frame, at: start, span: arc))
                continue
            }
            let u = CGFloat(i - lead) / CGFloat(length - lead)
            let index = arc.donor.lowerBound + Int((u * CGFloat(arc.donor.count - 1)).rounded())
            let frame = index < 780 ? f[index] : lookAhead(f[index], toward: f[3390 + i], tick: i - 120)
            let point: Anchor
            if i < crest {
                let t = CGFloat(i - lead) / CGFloat(crest - lead)
                point = bend(start, apex, t)
            } else {
                let t = CGFloat(i - crest) / CGFloat(length - crest)
                // Arrive with the same velocity as the next bakery frame.
                let velocity = Anchor(.market, after.x - end.x, after.y - end.y, after.size - end.height)
                point = bend(apex, end, t, velocity, duration: length - crest)
            }
            steps.append(RetargetedStep(frame, at: point, span: arc))
        }
        // Include the two following steps. The soles that support the turn
        // continue to support the first stride, even across the clip change.
        for frame in f[join..<(join + 60)] {
            steps.append(RetargetedStep(frame, at: .init(.market, frame.x, frame.y, frame.size), span: arc))
        }
        return RetargetedStep.planted(steps).map(\.frame)
    }

    private static func bend(
        _ a: Anchor, _ b: Anchor, _ t: CGFloat,
        _ v: Anchor = .init(.market, 0, 0, 0), duration: Int = 0
    ) -> Anchor {
        func value(_ k: KeyPath<Anchor, CGFloat>) -> CGFloat {
            let from = a[keyPath: k]
            let to = b[keyPath: k]
            return from + t * t * ((to - from) * (3 - 2 * t) - (1 - t) * CGFloat(duration) * v[keyPath: k])
        }
        return Anchor(.market, value(\.x), value(\.y), value(\.height))
    }

    private static func glance(from start: Frame, to view: Frame) -> Frame {
        let scale = start.size / view.size
        func still(_ p: Pose, angle: CGFloat? = nil) -> Pose {
            let x = start.x + ((p.restX ?? view.x) - view.x) * scale
            let y = start.y + ((p.restY ?? view.y) - view.y) * scale
            return Pose(
                x: x, y: y, size: start.size, facing: view.facing, cell: p.rest, rest: p.rest,
                restX: x, restY: y, angle: angle)
        }
        return Frame(
            x: start.x, y: start.y, size: start.size, facing: start.facing, torso: still(view.torso),
            hair: still(view.hair, angle: start.hair.angle), head: still(view.head, angle: start.head.angle),
            far: start.far, near: start.near)
    }

    // The original downhill glance looks toward a tall step. Keep the head
    // level here and lead the shoulders into the bakery path instead.
    private static func lookAhead(_ frame: Frame, toward next: Frame, tick: Int) -> Frame {
        let t = max(0, min(1, CGFloat(tick) / 20))
        let u = t * t * (3 - 2 * t)
        let p = frame.head
        let q = next.head
        let head = Pose(
            x: p.x, y: p.y, size: p.size, facing: q.facing, cell: q.cell, rest: p.rest,
            restX: p.restX, restY: p.restY, angle: (p.angle ?? 0) * (1 - u) + (q.angle ?? 0) * u)
        return Frame(
            x: frame.x, y: frame.y, size: frame.size, facing: frame.facing,
            torso: frame.torso, hair: frame.hair, head: head, far: frame.far, near: frame.near)
    }
}
