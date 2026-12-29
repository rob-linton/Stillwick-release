import Foundation

/// The smith crosses the road between the clockmaker and the inn on the
/// west street, or goes down to the bathhouse quay from the east forge.
/// Each action lasts up to the next point. Times are relative to departure.
enum SmithWalk {
    struct Point {
        let time: TimeInterval
        let x, y, height, facing: CGFloat
        let depth: StreetDepth
        let visible, walking, turning: Bool
    }

    // Keep the immutable tracks across animation rebuilds and previews.
    private static let east = makePath(on: .east)
    private static let west = makePath(on: .west)

    static func waypoints(on panel: StreetPanel) -> [Point] {
        switch panel {
        case .market: return []
        case .east: return east
        case .west: return west
        }
    }

    private static func makePath(on panel: StreetPanel) -> [Point] {
        typealias Mark = (time: TimeInterval, x: CGFloat, y: CGFloat, height: CGFloat)
        let road: [Mark]
        let depth: StreetDepth
        switch panel {
        case .market: return []
        case .east:
            depth = .eastWall
            road = [
                (0, 220, 1420, 395), (2, 519, 1404, 375), (4, 802, 1384, 354),
                (6, 1076, 1361, 348), (8, 1345, 1340, 342), (9.5, 1545, 1328, 340),
            ]
        case .west:
            depth = .clockmaker
            road = [
                (0, 196, 1097, 234), (2, 390, 1117, 266), (4, 610, 1155, 301),
                (6, 855, 1186, 325), (8, 1112, 1206, 334), (9.5, 1308, 1213, 335),
            ]
        }

        // Two 40-point steps each second at the 205-point drawing scale.
        // The intervals above vary with perspective. The return mirrors the
        // outward timing so a foot reaches the same mark on both crossings.
        let end = StreetTimes.smith(to: panel)
        func point(
            _ mark: Mark, time: TimeInterval, facing: CGFloat,
            walking: Bool = true, turning: Bool = false
        ) -> Point {
            let visible = time < end
            return Point(
                time: time, x: mark.x, y: mark.y, height: mark.height,
                facing: facing, depth: depth, visible: visible,
                walking: visible && walking, turning: turning)
        }
        let stop = road[road.count - 1]
        var path = road.dropLast().map { point($0, time: $0.time, facing: 1) }
        path.append(point(stop, time: stop.time, facing: 1, walking: false))
        path.append(point(stop, time: end - stop.time - 0.5, facing: 1, walking: false, turning: true))
        path += road.reversed().map { point($0, time: end - $0.time, facing: -1) }
        return path
    }
}
