import ImageIO
import QuartzCore

struct SeasonPlate {
    let date: VillageSeason
    let image: CGImage

    init?(_ panel: StreetPanel, _ season: VillageSeason, _ bundle: Bundle) {
        let name = "Season-\(panel.rawValue)-\(season.rawValue)"
        let options = [kCGImageSourceShouldCacheImmediately: true] as CFDictionary
        guard let url = bundle.url(forResource: name, withExtension: "png"),
              let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let decoded = CGImageSourceCreateImageAtIndex(source, 0, options) else { return nil }
        date = season
        image = decoded
    }
}

/// One transparent wash over the running film. Only that street's current
/// season is resident. The smaller stamps sit below the cast, the air above.
@MainActor
final class SeasonStage {
    let painting = CALayer(), air = CALayer()
    private let panel: StreetPanel
    private let bundle: Bundle
    private var current: VillageSeason?
    private var breeze: SeasonBreeze?
    private var playing = false
    private var previous: Int?
    private var initial: SeasonPlate?

    init(panel: StreetPanel, bundle: Bundle, prepared: SeasonPlate? = nil) {
        initial = prepared
        self.panel = panel
        self.bundle = bundle
        painting.name = "Stillwick.Season"
        air.name = "Stillwick.Breeze"
        painting.bounds = CGRect(origin: .zero, size: StreetJourney.size(for: panel))
        air.bounds = painting.bounds
        air.zPosition = 15
    }

    func update(_ state: VillageState, moving: Bool) {
        let ticks = state.elapsed, season = state.season
        let continuous = moving && previous.map { (0...2 * VillageClock.rate).contains(ticks - $0) } == true
        previous = moving ? ticks : nil
        let daylight = (5...18).contains(state.date.hour)
        let active = season != .summer || daylight
        if continuous && current == season && playing == active { return }

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }
        if !continuous { painting.removeAllAnimations() }
        if current != season {
            current = season
            if continuous {
                let dissolve = CATransition()
                dissolve.type = .fade
                dissolve.duration = 1.6
                painting.add(dissolve, forKey: kCATransition)
            }
            let plate = initial?.date == season ? initial : SeasonPlate(panel, season, bundle)
            painting.contents = plate?.image
            initial = nil
            painting.sublayers = nil
            SeasonOrnaments.place(on: painting, panel: panel, season: season)
            breeze = nil
        }
        playing = active
        if !active { breeze = nil }
        if breeze == nil { air.sublayers = nil }
        if active && breeze == nil {
            breeze = SeasonBreeze(in: air, panel: panel, season: season)
        }
        breeze?.present(at: ticks, moving: moving)
    }
}
