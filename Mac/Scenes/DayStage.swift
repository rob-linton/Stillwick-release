import AppKit
import QuartzCore

/// Project the same village minute on every street. The presenter already
/// supplies the clock. No display link, player, timer or full-size texture.
@MainActor
final class DayStage {
    let stage = CALayer()
    private let sky = CAGradientLayer()
    private let scale: CGFloat
    private var fixtures: [Fixture] = []
    private var ink: [DayInk: CGImage] = [:]
    private var colors: [CGColor] = []
    private var liveTick: Int?
    private var lastSeason: VillageSeason?

    private struct Fixture {
        let layer: CALayer
        let paint: DayInk
        let anchor: CGPoint
        let hours: DayHours
        let strength: CGFloat
        let motion: DayMotion
        var power: Float = 0
    }

    init(panel: StreetPanel) {
        stage.name = "Stillwick.Day"
        stage.zPosition = 20
        stage.bounds = CGRect(origin: .zero, size: StreetJourney.size(for: panel))
        scale = panel == .market ? 1 : 2
        sky.frame = stage.bounds
        sky.startPoint = CGPoint(x: 0.5, y: 1)
        sky.endPoint = CGPoint(x: 0.5, y: 0)
        sky.locations = DayPalette.stops.map { NSNumber(value: $0) }
        stage.addSublayer(sky)
        switch panel {
        case .market: market()
        case .east: east()
        case .west: west()
        }
    }

    deinit {
        // Dismissal can detach a live stage without first asking for a still.
        if liveTick != nil {
            sky.removeAllAnimations()
            for fixture in fixtures { fixture.layer.removeAllAnimations() }
        }
    }

    /// Artist coordinates start at the upper left on the 1584-wide market
    /// and 1720-wide wings. The compositor works in bottom-left route points.
    func add(_ paint: DayInk, _ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat,
             _ hours: DayHours, _ strength: CGFloat, _ motion: DayMotion = .fixed) {
        let layer = CALayer()
        layer.bounds = CGRect(x: 0, y: 0, width: width * scale, height: height * scale)
        if paint == .stars {
            let sx: CGFloat = Int(x).isMultiple(of: 2) ? -1 : 1
            let sy: CGFloat = Int(y).isMultiple(of: 2) ? -1 : 1
            layer.setAffineTransform(CGAffineTransform(scaleX: sx, y: sy))
        }
        let anchor = CGPoint(x: x * scale, y: stage.bounds.height - y * scale)
        layer.isHidden = true
        stage.addSublayer(layer)
        fixtures.append(Fixture(layer: layer, paint: paint, anchor: anchor, hours: hours,
                                strength: strength, motion: motion))
    }

    func update(_ state: VillageState, moving: Bool) {
        update(ticks: state.elapsed, moving: moving, season: state.season)
    }

    func update(ticks: Int, moving: Bool, season: VillageSeason? = nil) {
        let date = VillageDate(ticks: ticks)
        let local = date.hour * 60 + date.minute
        let minute = season?.sun(at: local) ?? local
        let continuing = moving && season == lastSeason &&
            liveTick.map { ticks >= $0 && ticks - $0 <= VillageClock.rate * 2 } == true
        lastSeason = season
        if continuing, liveTick.map({ VillageDate(ticks: $0) }) == date { return }
        let transition = continuing ? min(1, Double(ticks - (liveTick ?? ticks)) / Double(VillageClock.rate)) : 0
        liveTick = moving ? ticks : nil
        let highSun = DayPalette.highSun.contains(minute)
        if highSun && stage.isHidden { return }

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }
        stage.isHidden = highSun
        grade(highSun ? [] : DayPalette.colors(at: minute), transition: transition)
        for i in fixtures.indices {
            let fixture = fixtures[i]
            let light = Float(fixture.hours.light(local: local, sun: minute, season: season) * fixture.strength)
            if continuing && fixture.power == light { continue }
            fixtures[i].power = light
            let layer = fixture.layer
            guard light > 0 else {
                if !layer.isHidden {
                    layer.removeAllAnimations()
                    layer.isHidden = true
                    layer.contents = nil
                }
                continue
            }
            if layer.isHidden {
                layer.isHidden = false
                layer.opacity = 0
                if ink[fixture.paint] == nil { ink[fixture.paint] = fixture.paint.image() }
                layer.contents = ink[fixture.paint]
            }
            fixture.motion.place(layer, around: fixture.anchor, scale: scale, power: light,
                                 ticks: ticks, moving: moving, transition: transition)
        }
    }

    private func grade(_ next: [CGColor], transition: TimeInterval) {
        if transition == 0 || next.isEmpty { sky.removeAllAnimations() }
        if next.isEmpty {
            sky.isHidden = true
            sky.colors = nil
        } else if next != colors {
            sky.isHidden = false
            if transition > 0 && !colors.isEmpty {
                let fade = CABasicAnimation(keyPath: "colors")
                fade.fromValue = colors
                fade.toValue = next
                fade.duration = transition
                sky.add(fade, forKey: "colors")
            }
            sky.colors = next
        }
        colors = next
    }
}
