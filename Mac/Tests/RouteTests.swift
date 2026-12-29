import Foundation

@main struct RouteTests {
    static func main() throws {
        let data = try Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))
        let route = try JSONDecoder().decode(Delivery.self, from: data)
        precondition(route.valid)
        checkMap()
        checkDepth(.bakery, behind: (305, 755), clear: (355, 750))
        checkDepth(.casks, behind: (1515, 953), clear: (1450, 866))
        checkDepth(.eastWall, behind: (560, 1100), clear: (770, 1100))
        checkDepth(.peaches, behind: (3250, 1200), clear: (3000, 1200))
        checkDepth(.staircase, behind: (1655, 863), clear: (1725, 855))
        checkDepth(.clockmaker, behind: (476, 1100), clear: (630, 1140))
        checkTravel(.west, route, home: 3900, destination: .postOffice)
        checkTravel(.east, route, home: 664, destination: .river)
        precondition(StreetJourney(to: .market, route: route).sample(at: 0, on: .market) == nil)
        precondition(SmithWalk.waypoints(on: .market).isEmpty)
        checkSmith(.west)
        checkSmith(.east)
        print("Connected village routes, foreground masks, market hand-offs and planted footsteps passed")
    }

    static func checkMap() {
        for place in VillagePlace.allCases {
            let route = VillageMap.path(from: .bakery, to: place)!
            precondition(route.first == .bakery && route.last == place)
            precondition(Set(route).count == route.count)
        }
        precondition(
            VillageMap.path(from: .bakery, to: .forge, through: [.market]) == [.bakery, .steps, .towpath, .forge])
        precondition(VillageMap.path(from: .river, to: .postOffice, through: [.east, .west]) == nil)
        precondition(VillageMap.path(from: .bridge, to: .bridge, through: []) == nil)
        precondition(
            VillageMap.path(from: .river, to: .postOffice) == [
                .river, .canalSteps, .hydrangeas, .eastForge, .forge, .towpath, .steps,
                .bakery, .peaches, .westQuay, .postSteps, .postOffice,
            ])
    }

    static func checkDepth(_ depth: StreetDepth, behind: (Int, Int), clear: (Int, Int)) {
        let mask = depth.mask()!
        let size = StreetJourney.size(for: depth.panel)
        precondition(mask.width == Int(size.width) && mask.height == Int(size.height))
        precondition(mask.bitsPerPixel == 8 && (mask.isMask || mask.alphaInfo == .alphaOnly))
        let pixels = mask.dataProvider!.data! as Data
        precondition(pixels[behind.1 * mask.bytesPerRow + behind.0] == 0)
        precondition(pixels[clear.1 * mask.bytesPerRow + clear.0] == 255)
    }

    static func checkTravel(_ wing: StreetPanel, _ route: Delivery, home: Int, destination: VillagePlace) {
        let journey = StreetJourney(to: wing, route: route)
        let stop = VillageMap.anchor(destination)
        let start = route.frames[home]
        let duration = StreetJourney.duration(to: wing)
        precondition(journey.itinerary.contains(destination) && journey.itinerary.first == journey.itinerary.last)
        for time in [0, duration] {
            let f = journey.sample(at: time, on: .market)!.frame
            precondition(f.x == start.x && f.y == start.y && f.size == start.size && f.facing == start.facing)
            precondition(f.head.cell == start.head.cell && f.hair.cell == start.hair.cell)
            precondition(f.near.cell == start.near.cell && f.far.cell == start.far.cell)
        }
        for time in [-1, duration + 1, .nan, .infinity] {
            precondition(journey.sample(at: time, on: .market) == nil)
        }

        var sequence: [StreetPanel?] = []
        var stationary = 0
        var previous: StreetPose?
        for i in 0...Int(duration * Double(route.fps)) {
            let time = Double(i) / Double(route.fps)
            let poses = StreetPanel.allCases.compactMap { journey.sample(at: time, on: $0) }
            precondition(poses.count <= 1)
            let visible = poses.first?.depth.panel
            if sequence.last != visible { sequence.append(visible) }
            let current = poses.first
            if i > 0, (current == nil) != (previous == nil), let edge = current ?? previous {
                let f = edge.frame
                checkDoor(edge.depth, x: f.x, y: f.y, height: f.size)
            }
            if let f = current?.frame, f.x == stop.x && f.y == stop.y { stationary += 1 }
            if let a = previous, let b = current { checkStep(a.frame, b.frame) }
            previous = current
        }
        precondition(stationary > route.fps)
        precondition(sequence == [.market, nil, wing, nil, .market])
    }

    // Immediately before and after a transfer the foreground already covers
    // the traveller. Otherwise a cut would be visible on a stationary screen.
    static func checkDoor(_ depth: StreetDepth, x: CGFloat, y: CGFloat, height: CGFloat) {
        let mask = depth.mask()!
        let pixels = mask.dataProvider!.data! as Data
        for dx: CGFloat in [-0.18, 0, 0.18] {
            for dy: CGFloat in [0.1, 0.5, 0.9] {
                let u = Int(x + height * dx)
                let v = Int(y - height * dy)
                if (0..<mask.width).contains(u) && (0..<mask.height).contains(v) {
                    precondition(pixels[v * mask.bytesPerRow + u] == 0)
                }
            }
        }
    }

    static func checkStep(_ a: Delivery.Frame, _ b: Delivery.Frame) {
        func distance(_ u: Delivery.Pose, _ v: Delivery.Pose) -> CGFloat {
            hypot(v.x - u.x, v.y - u.y)
        }
        // On a turn the nearer foot changes. Track the same physical shoe
        // across the drawing swap and through all the authored clip joins.
        let same = a.facing == b.facing
        let left = distance(a.near, same ? b.near : b.far)
        let right = distance(a.far, same ? b.far : b.near)
        precondition(min(left, right) < 0.01)
        precondition(max(left, right) < a.size * 0.1)
        precondition(distance(a.head, b.head) < a.size * 0.05)
        precondition(hypot(b.x - a.x, b.y - a.y) < a.size * 0.03)
    }

    static func checkSmith(_ panel: StreetPanel) {
        let path = SmithWalk.waypoints(on: panel)
        let first = path.first!
        let last = path.last!
        precondition(first.time == 0 && last.time == StreetTimes.smith(to: panel))
        precondition(first.x == last.x && first.y == last.y && !last.visible)
        checkDoor(first.depth, x: first.x, y: first.y, height: first.height)
        precondition(path.filter(\.turning).count == 1)
        for (a, b) in zip(path, path.dropFirst()) {
            let interval = b.time - a.time
            precondition(a.visible && a.depth.panel == panel && interval > 0)
            if a.walking {
                let expected = interval * 80 * (a.height + b.height) / (2 * 205)
                precondition(abs((b.x - a.x) * a.facing - expected) < 2)
            } else {
                precondition(a.x == b.x && a.y == b.y && a.height == b.height)
                if a.turning { precondition(interval == 0.5 && a.facing == -b.facing) }
            }
        }
    }
}
