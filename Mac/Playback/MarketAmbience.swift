/// The market movie already knows when each fish lands. Keep that one
/// stereo stream in sync and let the village day shape its level. No
/// independent playback clock, extra player or callbacks during rest.
enum MarketAmbience {
    private static let levels: [(minute: Int, volume: Float)] = [
        (0, 0.045), (240, 0.045), (300, 0.19), (360, 0.42), (510, 0.42),
        (660, 0.33), (990, 0.33), (1090, 0.25), (1190, 0.10), (1300, 0.045), (1440, 0.045)
    ]

    static func level(at tick: Int) -> Float {
        let date = VillageDate(ticks: tick)
        let minute = date.hour * 60 + date.minute
        let index = levels.firstIndex { $0.minute > minute }!
        let a = levels[index-1], b = levels[index]
        let u = Float(minute - a.minute) / Float(b.minute - a.minute)
        return a.volume + (b.volume - a.volume) * u
    }

    /// Gains upstream of the player's own day/night fader. The crickets
    /// stay audible as the market falls quiet. No insects in the snow.
    static func night(at tick: Int, season: VillageSeason) -> (crickets: Float, cicadas: Float, water: Float) {
        let date = VillageDate(ticks: tick)
        let minute = date.hour * 60 + date.minute
        let dusk = season.sunset
        func rise(_ start: Int, _ end: Int) -> Float {
            let t = min(1, max(0, Float(minute - start) / Float(end - start)))
            return t * t * (3 - 2 * t)
        }
        let water = 1 - rise(255, 330) + rise(dusk - 40, dusk + 55)
        guard season != .winter else { return (0, 0, water) }
        let night = 1 - rise(215, 290) + rise(dusk - 25, dusk + 95)
        let evening = rise(dusk - 85, dusk + 20) - rise(1280, 1390)
        let level = level(at: tick)
        return (night * (season == .summer ? 0.052 : 0.036) / level,
                evening * (season == .summer ? 0.025 : 0.012) / level, water)
    }
}
