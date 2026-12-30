import CoreGraphics

extension VillageSeason {
    /// Stretch twilight around the same painted sky. The first shift leaves
    /// in the dawn glow even on the shortest days. Noon stays ungraded.
    func sun(at minute: Int) -> Int {
        let sunrise: Int
        switch self {
        case .spring: sunrise = 300
        case .summer: sunrise = 268
        case .autumn: sunrise = 312
        case .winter: sunrise = 330
        }
        func map(_ a: Int, _ b: Int, _ c: Int, _ d: Int) -> Int {
            c + ((minute - a) * (d - c) + (b - a) / 2) / (b - a)
        }
        if minute < sunrise { return map(0, sunrise, 0, 368) }
        if minute < 630 { return map(sunrise, 630, 368, 630) }
        if minute <= 808 { return minute }
        if minute < sunset { return map(808, sunset, 808, 1098) }
        return map(sunset, 1440, 1098, 1440)
    }
}

extension DayHours {
    func light(local: Int, sun: Int, season: VillageSeason?) -> CGFloat {
        switch self {
        case .room, .oven: return light(at: local)
        case .insects:
            switch season {
            case .winter: return 0
            case .spring, .autumn: return 0.38 * light(at: sun)
            case .summer: return light(at: sun > 950 ? min(1439, sun + 55) : sun)
            case nil: return light(at: sun)
            }
        default: return light(at: sun)
        }
    }
}
