import Foundation

/// An authored stretch ties the footfall timeline to landmarks. Ranges in
/// Delivery.json use an empty basket, and meet at matching left/right beats.
struct WalkSpan {
    let donor: ClosedRange<Int>
    let to: VillageMap.Anchor
    let mirrored: Bool
    let depth: StreetDepth

    init(_ depth: StreetDepth, _ donor: ClosedRange<Int>, _ to: VillageMap.Anchor, mirror: Bool = false) {
        self.depth = depth
        self.donor = donor
        self.to = to
        mirrored = mirror
    }
}

struct WalkPlan {
    typealias Anchor = VillageMap.Anchor
    struct Passage {
        let start: Anchor
        let spans: [WalkSpan]
        let duration: Double
    }

    let leave, away, returnHome: Passage
    let homeFrame: Int

    func frames(_ delivery: Delivery, count: Int) -> [StreetPose?] {
        func draw(_ path: Passage) -> [StreetPose] {
            let length = Int((path.duration * Double(StreetJourney.fps)).rounded())
            let scale = Double(path.spans.reduce(0) { $0 + $1.donor.count - 1 }) / Double(length)
            var samples: [RetargetedStep] = []
            samples.reserveCapacity(length)
            var first = 0
            for (i, span) in path.spans.enumerated() {
                let previous = i == 0 ? path.start : path.spans[i - 1].to
                let start = tangent(path, at: i - 1)
                let end = tangent(path, at: i)
                let n = span.donor.count - 1
                while samples.count < length {
                    let local = Double(samples.count) * scale - Double(first)
                    if local >= Double(n) { break }
                    let u = local / Double(n)
                    let source = delivery.frames[span.donor.lowerBound + Int(local.rounded())]
                    // Cubic Hermite interpolation eases into a stop and keeps
                    // the speed continuous over a run of stair treads.
                    func tween(_ key: KeyPath<Anchor, CGFloat>) -> CGFloat {
                        let a = previous[keyPath: key]
                        let b = span.to[keyPath: key]
                        let t = CGFloat(u)
                        let c = 1 - t
                        let delta = start[keyPath: key] * c - end[keyPath: key] * t
                        return a + (b - a) * t * t * (3 - 2 * t) + t * c * CGFloat(n) * delta
                    }
                    let anchor = Anchor(span.depth.panel, tween(\.x), tween(\.y), tween(\.height))
                    samples.append(RetargetedStep(source, at: anchor, span: span))
                }
                first += n
            }
            return RetargetedStep.planted(samples)
        }

        var outgoing = draw(leave)
        var incoming = draw(returnHome)
        let other = draw(away)
        let passage = count - outgoing.count - incoming.count - other.count
        guard passage >= 2, !outgoing.isEmpty else { return [] }
        let home = StreetPose(frame: delivery.frames[homeFrame], depth: leave.spans[0].depth)
        outgoing[0] = home
        incoming.append(home)
        let gap = [StreetPose?](repeating: nil, count: passage / 2)
        let back = [StreetPose?](repeating: nil, count: passage - passage / 2)
        var frames = outgoing.map(Optional.some)
        frames += gap
        frames += other.map(Optional.some)
        frames += back
        frames += incoming.map(Optional.some)
        return frames
    }

    // Limit the slope at a heading change. The artist may specify a stationary
    // pair of landmarks for a look, a rest, or a change of expression.
    private func tangent(_ path: Passage, at i: Int) -> Anchor {
        let a = path.spans
        guard i >= 0, i + 1 < a.count else { return Anchor(.market, 0, 0, 0) }
        let before = i == 0 ? path.start : a[i - 1].to
        func slope(_ key: KeyPath<Anchor, CGFloat>) -> CGFloat {
            let left = (a[i].to[keyPath: key] - before[keyPath: key]) / CGFloat(a[i].donor.count - 1)
            let right = (a[i + 1].to[keyPath: key] - a[i].to[keyPath: key]) / CGFloat(a[i + 1].donor.count - 1)
            return left * right > 0 ? 2 * left * right / (left + right) : 0
        }
        return Anchor(a[i].depth.panel, slope(\.x), slope(\.y), slope(\.height))
    }
}
