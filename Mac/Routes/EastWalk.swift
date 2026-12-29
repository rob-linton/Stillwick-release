import Foundation

/// Leave the smith by the lower barrel, emerge behind the hydrangeas on
/// the opposite face of the forge, and look across the water to the baths.
enum EastWalk {
    private static let forge = VillageMap.anchor(.forge)
    private static let barrels = VillageMap.Anchor(.market, 1604, 1031, 209)
    private static let look = VillageMap.anchor(.river)
    private static let gate = VillageMap.anchor(.eastForge)

    static let plan = WalkPlan(
        leave: .init(
            start: forge,
            spans: [
                WalkSpan(.casks, 664...719, .init(.market, 1290, 929, 192)),
                WalkSpan(.casks, 2816...2895, .init(.market, 1410, 960, 199), mirror: true),
                WalkSpan(.casks, 2895...3028, barrels, mirror: true),
            ], duration: 4.4),
        away: .init(
            start: gate,
            spans: [
                WalkSpan(.eastWall, 1946...2121, VillageMap.anchor(.hydrangeas)),
                WalkSpan(.eastWall, 1946...2062, VillageMap.anchor(.canalSteps)),
                WalkSpan(.eastWall, 944...1105, look, mirror: true),
                WalkSpan(.eastWall, 1306...1492, look),
                WalkSpan(.eastWall, 1492...1584, .init(.east, 1213, 1192, 225)),
                WalkSpan(.eastWall, 1024...1189, .init(.east, 927, 1118, 199)),
                WalkSpan(.eastWall, 918...1077, .init(.east, 644, 1046, 176)),
                WalkSpan(.eastWall, 918...1160, .init(.east, 315, 1001, 158)),
            ], duration: 16.6),
        returnHome: .init(
            start: barrels,
            spans: [
                WalkSpan(.casks, 891...997, .init(.market, 1360, 953, 195)),
                WalkSpan(.casks, 1160...1247, .init(.market, 1261, 937, 193)),
                WalkSpan(.casks, 1247...1306, forge),
                WalkSpan(.casks, 652...664, forge),
            ], duration: 4.2),
        homeFrame: 664
    )
}
