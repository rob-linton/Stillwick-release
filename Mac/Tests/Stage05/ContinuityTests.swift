import Foundation
import QuartzCore

/// Exercise the same run slicing as Core Animation, including both sides
/// of each variable-length hold and the wrap to the following delivery.
@main struct ContinuityTests {
    typealias Frame = Delivery.Frame

    static func main() throws {
        let data = try Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))
        let route = try JSONDecoder().decode(Delivery.self, from: data)
        precondition(route.valid)
        let hips = hipOffsets(in: route)
        var joins = Set<String>()
        for panel in StreetPanel.allCases {
            let trip = StreetJourney(to: panel, route: route)
            for number in [0, 1] {
                let job = Errand(number: number, previous: .market, available: District([panel]), seed: 557)
                precondition(job.visit.panel == panel && job.bridge == (number == 0))
                let plan = Schedule(job)
                var previous = route.frames.last
                var last = Activity.leave
                for activity in plan.spans {
                    let crossing = activity.action == .west || activity.action == .east
                    let path = WalkingPath(
                        activity: activity, panel: .market, route: route,
                        trip: crossing ? trip : nil)
                    precondition(path.runs.first?.first == 0 && path.runs.last?.end == activity.length)
                    joins.insert(last.rawValue + " → " + activity.action.rawValue)
                    check(path, following: previous)
                    if crossing {
                        let side = WalkingPath(activity: activity, panel: panel, route: route, trip: trip)
                        precondition(side.runs.count == 1 && path.runs.count == 2)
                        let run = side.runs[0]
                        precondition(path.runs[0].end < run.first && run.end < path.runs[1].first)
                        check(side, following: nil)
                        checkAlignment(run, route: route, hips: hips)
                    }
                    if activity.action == .shortcut {
                        let f = path.runs[0].frames
                        // Begin on the river view. The controls rejoin the
                        // regular path well before the bakery steps.
                        precondition(f.first?.head.cell == route.frames[1492].head.cell)
                        precondition(f[200].torso.cell == route.frames[3590].torso.cell)
                        checkAlignment(path.runs[0], route: route, hips: hips)
                    }
                    previous = path.runs.last?.frames.last
                    last = activity.action
                }
            }
        }
        precondition(joins.count == 19)
        print("All \(joins.count) apprentice transitions, shortcut, shoulder pitch and shoe contacts passed")
    }

    static func check(_ path: WalkingPath, following prior: Frame?) {
        var previous = prior
        for run in path.runs {
            for f in run.frames {
                // The empty basket stays in one hand. Only individual leg
                // poses may be reversed. The moving hair is in screen space.
                precondition(f.hair.facing == 1)
                if let a = previous { compare(a, f) }
                previous = f
            }
            previous = nil  // No comparison across a hidden doorway.
        }
    }

    // Recover the hip location of each drawing in shoe-local coordinates.
    // A planted shoe must not leave the thigh dangling outside the coat.
    static func hipOffsets(in route: Delivery) -> [Int: CGPoint] {
        var offsets = [Int: CGPoint]()
        for f in route.frames {
            for p in [f.near, f.far] {
                offsets[p.cell] = CGPoint(
                    x: (f.x - p.x) * p.facing / p.size,
                    y: (f.y - 0.53 * f.size - p.y) / p.size)
            }
        }
        return offsets
    }

    static func checkAlignment(_ run: WalkingPath.Run, route: Delivery, hips: [Int: CGPoint]) {
        for part in [\Frame.far, \.near] {
            let group = route.walking(part, on: route.legs, segment: run.frames)
            let track = group.animations?.compactMap { $0 as? CAKeyframeAnimation }
                .first { $0.keyPath == "transform.rotation.z" }
            guard let track, let angles = track.values as? [NSNumber] else {
                fatalError("Missing ankle rotation")
            }
            precondition(track.isAdditive && angles.count == run.frames.count + 1)
            for (f, a) in zip(run.frames, angles) {
                let p = route.track(part, at: f)
                let angle = p.angle ?? 0
                precondition(abs(a.doubleValue + p.facing * angle) < 1e-6)
                let d = hips[p.cell]!
                let x = p.x + p.size * p.facing * (d.x * cos(angle) - d.y * sin(angle))
                let y = p.y + p.size * (d.x * sin(angle) + d.y * cos(angle))
                precondition(hypot(x - f.x, y - f.y + f.size * 0.53) < f.size * 0.15)
            }
        }
    }

    static func compare(_ a: Frame, _ b: Frame) {
        func distance(_ p: Delivery.Pose, _ q: Delivery.Pose) -> CGFloat {
            hypot(p.x - q.x, p.y - q.y)
        }
        let same = a.facing == b.facing
        let near = distance(a.near, same ? b.near : b.far)
        let far = distance(a.far, same ? b.far : b.near)
        precondition(min(near, far) < 0.01, "Lost both supporting feet")
        precondition(max(near, far) < a.size * 0.09, "Swinging shoe skipped a step")
        for (p, q) in [(a.near, same ? b.near : b.far), (a.far, same ? b.far : b.near)] {
            let angle = p.facing * (p.angle ?? 0)
            let next = q.facing * (q.angle ?? 0)
            precondition(abs(next) <= 0.16 && abs(angle - next) <= 0.031)
        }
        precondition(abs(a.size - b.size) < a.size * 0.01)
        for key in [\Frame.torso, \.head, \.hair] {
            let p = a[keyPath: key]
            let q = b[keyPath: key]
            precondition(distance(p, q) < a.size * 0.035, "Body jumped between takes")
            precondition(abs((p.angle ?? 0) - (q.angle ?? 0)) < 0.055, "Abrupt change of pitch")
        }
    }
}
