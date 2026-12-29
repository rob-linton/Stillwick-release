import Foundation

/// The post office landing lies beyond the eastern stair rail. Approach
/// from in front of it and follow the outer treads up to the lantern.
enum WestWalk {
    private static let bakery = VillageMap.anchor(.bakery)
    private static let kitchen = VillageMap.Anchor(.market, 165, 818, 162)
    private static let shop = VillageMap.anchor(.peaches)
    private static let quay = VillageMap.anchor(.westQuay)
    private static let stairs = VillageMap.anchor(.postSteps)
    private static let office = VillageMap.anchor(.postOffice)

    static let plan = WalkPlan(
        leave: .init(
            start: bakery,
            spans: [
                WalkSpan(.bakery, 3900...3918, bakery),
                WalkSpan(.bakery, 2975...3142, kitchen),
            ], duration: 2.8),
        away: .init(
            start: shop,
            spans: [
                WalkSpan(.peaches, 2789...2948, .init(.west, 2954, 1382, 289)),
                WalkSpan(.peaches, 863...1077, quay),
                WalkSpan(.peaches, 918...1077, .init(.west, 2046, 1250, 242)),
                WalkSpan(.peaches, 1584...1643, stairs),
                WalkSpan(.peaches, 1643...1700, .init(.west, 1920, 1136, 222)),
                WalkSpan(.staircase, 1643...1700, .init(.west, 1884, 1077, 211)),
                WalkSpan(.staircase, 1643...1700, .init(.west, 1835, 1023, 202)),
                WalkSpan(.staircase, 1643...1700, .init(.west, 1796, 971, 193)),
                WalkSpan(.staircase, 1700...1757, .init(.west, 1741, 925, 183)),
                WalkSpan(.staircase, 1757...1820, .init(.west, 1701, 885, 173)),
                WalkSpan(.staircase, 1700...1757, .init(.west, 1691, 864, 168), upper: (1820, 1887), ticks: 67),
                WalkSpan(.staircase, 1275...1306, .init(.west, 1698, 861, 167), upper: (1887, 1946), ticks: 59),
                WalkSpan(.staircase, 697...719, .init(.west, 1706, 857, 166), upper: (2091, 2150), ticks: 59),
                WalkSpan(.staircase, 2274...2356, office),
                WalkSpan(.staircase, 2356...2488, office),
                WalkSpan(.staircase, 3269...3325, .init(.west, 1739, 892, 173)),
                WalkSpan(.staircase, 3328...3388, .init(.west, 1757, 934, 185)),
                WalkSpan(.staircase, 3328...3388, .init(.west, 1799, 979, 194)),
                WalkSpan(.staircase, 3328...3388, .init(.west, 1838, 1029, 204)),
                WalkSpan(.staircase, 3328...3388, .init(.west, 1893, 1084, 214)),
                WalkSpan(.staircase, 3328...3388, .init(.west, 1922, 1138, 223)),
                WalkSpan(.peaches, 3328...3388, stairs),
                WalkSpan(.peaches, 3388...3419, .init(.west, 2062, 1247, 243)),
                WalkSpan(.peaches, 1946...2180, quay, upper: (2320, 2091), ticks: 214),
                WalkSpan(.peaches, 1946...2180, .init(.west, 2986, 1390, 291), ticks: 214),
                WalkSpan(.peaches, 1946...2180, shop, ticks: 214),
            ], duration: 30),
        returnHome: .init(
            start: kitchen,
            spans: [
                WalkSpan(.bakery, 2180...2274, .init(.market, 325, 791, 156)),
                WalkSpan(.bakery, 2274...2356, .init(.market, 376, 785, 155)),
                WalkSpan(.bakery, 2673...2759, bakery),
                WalkSpan(.bakery, 3866...3900, bakery),
            ], duration: 4.4),
        homeFrame: 3900
    )
}
