import CoreGraphics

/// One colour ramp runs from sky to cobbles across all three streets.
/// The top of the bank catches the last sun after the roofs are in shade.
enum DayPalette {
    static let stops: [Double] = [0, 0.13, 0.26, 0.36, 0.5, 0.69, 1]
    static let highSun = 630...808

    // sRGB plus opacity. Noon leaves the original painted colours intact.
    private static let midnight: [Int] = [
        0x030a28ef, 0x0c1540e4, 0x1a1e64c9, 0x131650c2, 0x05062fbf, 0x020728ab, 0x040f31a5
    ]
    private static let blueHour: [Int] = [
        0x11114ccd, 0x382578b2, 0xa04b8f92, 0xd3788774, 0x32206193, 0x1a184d96, 0x1c204986
    ]
    private static let sunrise: [Int] = [
        0x54599b52, 0xf2748863, 0xffae5969, 0xffdf8543, 0xffaf6426, 0x69275f3d, 0x321d553b
    ]
    private static let morning: [Int] = [
        0x547fd00a, 0xffc17a19, 0xffde8d2d, 0xffe9a230, 0xffcc761b, 0xffbf6b12, 0x76395611
    ]
    private static let clear = [Int](repeating: 0, count: stops.count)
    private static let afternoon: [Int] = [
        0x33447818, 0xff946830, 0xffad6f4c, 0xffce834f, 0xffb45631, 0xfb8f4d23, 0x97475728
    ]
    private static let sunset: [Int] = [
        0x2b1467a5, 0xc52e6d84, 0xff68278b, 0xffb0536a, 0xb63a474b, 0x42104e64, 0x28103664
    ]
    private static let hours: [(Int, [Int])] = [
        (0, midnight), (255, midnight), (322, blueHour), (368, sunrise),
        (465, morning), (highSun.lowerBound, clear), (highSun.upperBound, clear), (998, afternoon),
        (1098, sunset), (1152, blueHour), (1235, midnight), (1440, midnight)
    ]

    static func color(_ rgb: Int, _ alpha: CGFloat = 1) -> CGColor {
        CGColor(srgbRed: CGFloat((rgb >> 16) & 255) / 255,
                green: CGFloat((rgb >> 8) & 255) / 255,
                blue: CGFloat(rgb & 255) / 255, alpha: alpha)
    }

    static func colors(at minute: Int) -> [CGColor] {
        let i = hours.firstIndex { $0.0 > minute }!
        let (start, a) = hours[i - 1], (end, b) = hours[i]
        let t = CGFloat(minute - start) / CGFloat(end - start)
        // Interpolate premultiplied channels to avoid dirty grey as daylight clears.
        return zip(a, b).map { lhs, rhs in
            let p = (1 - t) * CGFloat(lhs & 255), q = t * CGFloat(rhs & 255)
            func channel(_ bits: Int) -> CGFloat {
                let value = CGFloat((lhs >> bits) & 255) * p + CGFloat((rhs >> bits) & 255) * q
                return value / (255 * max(0.001, p + q))
            }
            return CGColor(srgbRed: channel(24), green: channel(16), blue: channel(8),
                           alpha: (p + q) / 255)
        }
    }
}

/// Times are village minutes since midnight. Houses retire independently
/// while the all-night lamps still pick out the stairs and river crossings.
enum DayHours {
    case street, stars, insects, mist, sunset
    case room(Int), oven

    func light(at minute: Int) -> CGFloat {
        func rise(_ start: Int, _ end: Int) -> CGFloat {
            let t = CGFloat(max(0, min(end - start, minute - start))) / CGFloat(end - start)
            return t * t * (3 - 2 * t)
        }
        switch self {
        case .street: return 1 - rise(347, 423) + rise(1038, 1125)
        case .stars: return 1 - rise(247, 330) + rise(1136, 1232)
        case .insects: return 1 - rise(95, 262) + rise(1093, 1167)
        case .mist: return rise(273, 366) - rise(366, 481)
        case .sunset: return rise(980, 1090) - rise(1090, 1158)
        case .oven: return rise(238, 292) - rise(363, 443) + rise(1000, 1085) - rise(1250, 1288)
        case .room(let group):
            let open = 1032 + group * 16, close = 1240 + group * 28
            let dawn = 294 + group * 14
            return rise(open, open + 12) - rise(close, close + 18)
                + rise(dawn, dawn + 18) - rise(388, 438)
        }
    }
}
