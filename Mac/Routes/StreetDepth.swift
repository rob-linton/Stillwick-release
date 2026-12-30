import CoreGraphics
import Foundation

/// Masks use the same top-left grid as the route. The bow and hand may
/// disappear behind different portions of a timber, step or flower edge.
enum StreetDepth: Hashable {
    case bakery, casks, eastWall, peaches, staircase, clockmaker, hydrangeaStall, teaGarden, bridgeEnd

    var panel: StreetPanel {
        switch self {
        case .bakery, .casks, .hydrangeaStall, .bridgeEnd: return .market
        case .eastWall, .teaGarden: return .east
        case .peaches, .staircase, .clockmaker: return .west
        }
    }

    func mask(including base: CGImage? = nil) -> CGImage? {
        let size = StreetJourney.size(for: panel)
        // Only alpha matters on a CALayer mask. A side street takes just
        // under 5 MB here. The presenter can share one mask across all steps.
        guard
            let c = CGContext(
                data: nil, width: Int(size.width), height: Int(size.height),
                bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceGray(),
                bitmapInfo: CGImageAlphaInfo.alphaOnly.rawValue)
        else { return nil }
        let bounds = CGRect(origin: .zero, size: size)
        if let base { c.draw(base, in: bounds) }
        else { c.fill(bounds) }
        c.translateBy(x: 0, y: size.height)
        c.scaleBy(x: 1, y: -1)
        c.setBlendMode(.clear)
        for path in outlines {
            c.beginPath()
            for (x, y) in path {
                if c.isPathEmpty { c.move(to: CGPoint(x: x, y: y)) } else { c.addLine(to: CGPoint(x: x, y: y)) }
            }
            c.closePath()
            c.fillPath()
        }
        return c.makeImage()
    }

    private typealias Polygon = [(CGFloat, CGFloat)]
    private var outlines: [Polygon] {
        switch self {
        case .bridgeEnd:
            return [[(1230, 430), (1584, 430), (1584, 713), (1150, 713),
                     (1150, 653), (1182, 618), (1215, 613), (1241, 589), (1222, 555)]]
        case .hydrangeaStall:
            // The hydrangeas and their wall obscure the path into the square.
            return [[(0, 420), (472, 420), (489, 496), (530, 502), (552, 517),
                     (570, 536), (582, 542), (611, 584), (604, 601), (592, 623),
                     (598, 648), (619, 660), (628, 691), (650, 714), (635, 741),
                     (621, 757), (616, 787), (503, 825), (0, 835)]]
        case .teaGarden:
            // Leave the tea table behind a caller. The wisteria and
            // foreground leaves obscure the right-hand end of the lane.
            return [[(3440, 880), (3406, 880), (3402, 1038), (3356, 1066),
                     (3338, 1106), (3294, 1112), (3258, 1167), (3214, 1170),
                     (3170, 1214), (3150, 1250), (3100, 1282), (3090, 1328),
                     (3040, 1362), (3039, 1440), (3440, 1440)]]
        case .bakery:
            return [
                [
                    (0, 320), (255, 320), (255, 693), (246, 693), (246, 705), (295, 705), (295, 490),
                    (321, 490), (321, 794), (295, 794), (295, 717), (289, 717), (289, 795), (0, 864),
                ]
            ]
        case .casks:
            return [
                [
                    (1477, 832), (1481, 828), (1497, 823), (1516, 820), (1539, 818),
                    (1539, 786), (1548, 781), (1562, 779), (1584, 779), (1584, 992), (1477, 992),
                    (1477, 978), (1475, 972), (1476, 940), (1478, 937), (1478, 877), (1475, 871), (1475, 861),
                    (1477, 859),
                ]
            ]
        case .eastWall:
            return [
                [
                    (0, 550), (433, 550), (433, 894), (454, 889), (460, 898), (483, 898), (503, 910),
                    (502, 923), (523, 922), (549, 934), (546, 943), (536, 946), (552, 953), (571, 961),
                    (587, 976), (568, 986), (581, 1003), (609, 994), (631, 1002), (646, 1026), (670, 1027),
                    (681, 1035), (655, 1042), (683, 1050), (674, 1062), (697, 1071), (711, 1093),
                    (676, 1081), (695, 1107), (703, 1122), (703, 1140), (688, 1132), (686, 1157),
                    (673, 1146), (687, 1175), (683, 1196), (661, 1176), (641, 1187), (640, 1204),
                    (674, 1197), (661, 1218), (690, 1226), (699, 1247), (672, 1238), (675, 1263),
                    (667, 1261), (660, 1291), (686, 1286), (700, 1299), (720, 1295), (706, 1311),
                    (725, 1320), (740, 1345), (722, 1338), (731, 1373), (714, 1363), (725, 1440), (0, 1440),
                ]
            ]
        case .peaches:
            return [
                [
                    (3171, 640), (3440, 640), (3440, 1440), (2988, 1440), (3004, 1390), (3027, 1374),
                    (3035, 1357), (3061, 1348), (3069, 1329), (3094, 1323), (3097, 1309),
                    (3095, 1286), (3089, 1265), (3094, 1255), (3113, 1244), (3110, 1222),
                    (3120, 1208), (3136, 1200), (3131, 1188), (3138, 1167), (3154, 1160), (3171, 1163),
                ]
            ]
        case .clockmaker:
            // West wall, hydrangeas and the glazed pot at the counter.
            return [
                [
                    (0, 520), (359, 520), (359, 1009), (378, 1002), (388, 1004),
                    (376, 979), (388, 978), (403, 985), (407, 998), (419, 989), (439, 988),
                    (447, 994), (454, 1010), (439, 1003), (427, 1011), (451, 1019), (465, 1018),
                    (491, 1024), (505, 1039), (505, 1047), (530, 1051), (545, 1058), (562, 1074),
                    (567, 1090), (562, 1102), (579, 1104), (593, 1123), (576, 1118), (591, 1135),
                    (599, 1173), (574, 1161), (589, 1192), (572, 1184), (571, 1215), (548, 1192),
                    (544, 1203), (526, 1192), (541, 1214), (547, 1236), (542, 1272),
                    (523, 1326), (426, 1337), (0, 1337),
                ]
            ]
        case .staircase:
            // The treads lie in front of the right-hand rail. Only the lamp
            // and the flowers on the near side can cover a climber.
            return [
                [
                    (1650, 755), (1686, 755), (1686, 815), (1677, 817), (1677, 976), (1638, 976),
                    (1638, 835), (1624, 831), (1624, 790),
                ],
                [
                    (1560, 912), (1685, 912), (1696, 928), (1703, 925), (1708, 944), (1704, 954),
                    (1719, 968), (1709, 971), (1731, 974), (1756, 981), (1771, 1003), (1785, 1025),
                    (1773, 1018), (1790, 1038), (1784, 1048), (1793, 1067), (1782, 1061), (1788, 1083),
                    (1777, 1087), (1790, 1104), (1775, 1101), (1799, 1116), (1806, 1134), (1820, 1133),
                    (1833, 1154), (1848, 1164), (1837, 1163), (1851, 1181), (1840, 1181), (1866, 1204),
                    (1868, 1213), (1880, 1227), (1560, 1227),
                ],
            ]
        }
    }
}
