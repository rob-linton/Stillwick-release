import QuartzCore

/// Independent periods keep the petals from falling in waves. The saved
/// village tick supplies each starting phase. No per-frame application work.
@MainActor
final class SeasonBreeze {
    private struct Drift {
        let sprite: CALayer
        let period, offset: Int
        let poses: [CGPoint]
        let opacity: [Float]
        let turns: [CGFloat]

        func present(at ticks: Int, moving: Bool, butterfly: Bool) {
            let phase = (ticks + offset) % period
            let index = Double(phase * (poses.count - 1)) / Double(period)
            let i = Int(index), k = CGFloat(index - Double(i))
            let a = poses[i], b = poses[i + 1]
            sprite.position = CGPoint(x: a.x + k*(b.x-a.x), y: a.y + k*(b.y-a.y))
            sprite.opacity = opacity[i] + Float(k) * (opacity[i + 1] - opacity[i])
            let turn = turns[i] + k * (turns[i + 1] - turns[i])
            let key = butterfly ? "transform.scale.x" : "transform.rotation.z"
            sprite.setAffineTransform(butterfly ? CGAffineTransform(scaleX: turn, y: 1) :
                                        CGAffineTransform(rotationAngle: turn))
            guard moving else { sprite.removeAllAnimations(); return }
            func animate(_ key: String, _ values: [Any]) {
                let sequence = CAKeyframeAnimation(keyPath: key)
                sequence.values = values
                sequence.duration = Double(period) / Double(VillageClock.rate)
                sequence.timeOffset = Double(phase) / Double(VillageClock.rate)
                sequence.repeatCount = .infinity
                sprite.add(sequence, forKey: key)
            }
            animate("position", poses.map { NSValue(point: $0) })
            animate("opacity", opacity)
            if turns.contains(where: { $0 != 0 }) { animate(key, turns) }
        }
    }

    private var drifts: [Drift] = []
    private let butterfly: Bool

    init(in air: CALayer, panel: StreetPanel, season: VillageSeason) {
        butterfly = season == .summer
        let snow = season == .winter
        let count = snow ? 54 : butterfly ? 5 : 18
        let images = (0..<3).map { SeasonInk.draw(season, variant: $0) }
        let unit: CGFloat = panel == .market ? 1 : 2
        let width = air.bounds.width / unit, height = air.bounds.height / unit
        let seed = panel == .market ? 1584 : panel == .east ? 970 : 572
        var random = VillageRandom(seed: UInt64(seed))
        func fraction() -> CGFloat { CGFloat(random.choose(10000)) / 10000 }
        for i in 0..<count {
            let size = 0.5 + fraction() * 0.64
            let period = Int((butterfly ? 10 : snow ? 24 : 17) * (1.4 - size * 0.42) * 60)
            let offset = random.choose(period)
            let phase = fraction() * 2 * .pi
            let x = width * (CGFloat(i) + fraction()) / CGFloat(count)
            let y = height * (butterfly ? 0.16 + 0.24 * fraction() : snow ? 1.03 : 0.58 + 0.33 * fraction())
            let wind = (butterfly ? 72 : 94 + 110 * fraction()) * size
            let sprite = CALayer()
            sprite.contents = images[i % 3]
            sprite.bounds = CGRect(x: 0, y: 0, width: 24 * unit * size, height: 24 * unit * size)
            air.addSublayer(sprite)
            let samples = butterfly ? 192 : 48
            var poses: [CGPoint] = [], opacity: [Float] = [], turns: [CGFloat] = []
            for j in 0...samples {
                let t = CGFloat(j) / CGFloat(samples)
                let arc = t * 2 * .pi
                let sway = sin(arc * 3 + phase)
                let xx = butterfly ? x + wind * cos(arc) + 17 * sway :
                    x + wind * (t - 0.5) + (snow ? 11 : 32) * sway + 12 * sin(arc + phase)
                let yy = butterfly ? y + 22 * sway + 8 * sin(7 * arc) :
                    y - t * (y + 18) + (snow ? 4 : 13) * cos(arc * 3 + phase)
                poses.append(CGPoint(x: xx * unit, y: yy * unit))
                let fade = butterfly ? 1 : min(1, min(10 * t, 8 * (1 - t)))
                opacity.append(Float(fade * min(1, size + 0.12)))
                turns.append(butterfly ? 0.61 + 0.39 * sin(arc * 35 + phase) :
                    snow ? 0 : phase + 0.85 * sway + 0.24 * cos(arc * 5))
            }
            drifts.append(Drift(sprite: sprite, period: period, offset: offset,
                                poses: poses, opacity: opacity, turns: turns))
        }
    }

    func present(at ticks: Int, moving: Bool) {
        for drift in drifts { drift.present(at: ticks, moving: moving, butterfly: butterfly) }
    }
}
