import Foundation

/// An authored stretch ties the footfall timeline to landmarks. Ranges in
/// Delivery.json use an empty basket, and meet at matching left/right beats.
struct WalkSpan {
    let donor: ClosedRange<Int>
    let to: VillageMap.Anchor
    let mirrored: Bool
    let depth: StreetDepth
    // An upper-body sequence can run through the painted profiles in either
    // direction without reversing the walk or switching the basket hand.
    let upper: (from: Int, to: Int)?
    let ticks: Int

    init(
        _ depth: StreetDepth, _ donor: ClosedRange<Int>, _ to: VillageMap.Anchor, mirror: Bool = false,
        upper: (Int, Int)? = nil, ticks: Int? = nil
    ) {
        self.depth = depth
        self.donor = donor
        self.to = to
        mirrored = mirror
        self.upper = upper
        self.ticks = ticks ?? donor.count - 1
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
            let scale = Double(path.spans.reduce(0) { $0 + $1.ticks }) / Double(length)
            var samples: [RetargetedStep] = []
            var joins = [Int]()
            samples.reserveCapacity(length)
            var first = 0
            for (i, span) in path.spans.enumerated() {
                if i > 0, path.spans[i - 1].donor.upperBound != span.donor.lowerBound || span.upper != nil {
                    joins.append(samples.count)
                }
                let previous = i == 0 ? path.start : path.spans[i - 1].to
                let start = tangent(path, at: i - 1)
                let end = tangent(path, at: i)
                let n = span.ticks
                while samples.count < length {
                    let local = Double(samples.count) * scale - Double(first)
                    if local >= Double(n) { break }
                    let u = local / Double(n)
                    let source = delivery.frames[
                        span.donor.lowerBound + Int((u * Double(span.donor.count - 1)).rounded())]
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
                    let upper = span.upper.map { cue in
                        delivery.frames[cue.from + Int((Double(cue.to - cue.from) * u).rounded())]
                    }
                    samples.append(RetargetedStep(source, at: anchor, span: span, upper: upper))
                }
                first += n
            }
            RetargetedStep.easeJoins(joins, in: &samples)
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
            let left = (a[i].to[keyPath: key] - before[keyPath: key]) / CGFloat(a[i].ticks)
            let right = (a[i + 1].to[keyPath: key] - a[i].to[keyPath: key]) / CGFloat(a[i + 1].ticks)
            return left * right > 0 ? 2 * left * right / (left + right) : 0
        }
        return Anchor(a[i].depth.panel, slope(\.x), slope(\.y), slope(\.height))
    }
}
