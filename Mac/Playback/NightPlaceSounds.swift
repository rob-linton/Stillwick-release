extension PostScore {
    /// The four bits immediately below the movie anchor are independent
    /// of the airship, so a plane can pass during a work shift.
    enum Craft: Int, CaseIterable {
        case quiet, measure, drive, saw, sand, tack, dig, plant, water, wind, brush, light, read, feed

        func perform(_ play: (Int, Int, Float) -> Void) {
            switch self {
            case .quiet: break
            case .measure: play(48, 840, 0.72); play(48, 960, 0.55)
            case .drive: play(44, 820, 0.77); play(44, 900, 0.85); play(44, 980, 0.65)
            case .saw, .sand:
                let gain: Float = self == .saw ? 0.84 : 0.51
                for n in 0..<4 { play(45, 810 + n*60, gain); play(45, 840 + n*60, gain*0.6) }
            case .tack: play(44, 795, 0.5); play(44, 900, 0.55); play(44, 1003, 0.48)
            case .dig: play(46, 820, 0.74); play(46, 900, 0.88); play(46, 980, 0.77)
            case .plant: play(46, 900, 0.78); play(48, 936, 0.77)
            case .water: play(40, 790, 0.8); play(40, 825, 0.58); play(40, 945, 0.78); play(40, 980, 0.6)
            case .wind: play(47, 795, 0.86); play(47, 900, 0.76); play(47, 1003, 0.67)
            case .brush: play(38, 810, 0.48); play(38, 900, 0.58); play(38, 990, 0.48)
            case .light: play(48, 900, 0.72)
            case .read: play(30, 835, 0.45); play(30, 971, 0.39)
            case .feed: play(35, 895, 0.57)
            }
        }
    }
}
