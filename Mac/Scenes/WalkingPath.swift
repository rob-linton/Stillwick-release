import CoreGraphics
import Foundation

/// A clip owns only the intervals when the traveller is visible on this
/// panel. The two hosts use exactly the same top-down drawing coordinates.
struct WalkingPath {
    enum Depth: Hashable { case street, bridge, route(StreetDepth) }
    struct Run {
        let first: Int
        let frames: [Delivery.Frame]
        let masks: [Depth]
        var end: Int { first + frames.count }
    }
    let runs: [Run]
    let length: Int

    init(activity: ActivitySpan, panel: StreetPanel, route: Delivery, trip: StreetJourney?) {
        length = activity.length
        if let trip {
            var paths = [Run]()
            var frames = [Delivery.Frame](), depths = [Depth]()
            func flush(_ tick: Int) {
                if frames.isEmpty { return }
                paths.append(Run(first: tick - frames.count, frames: frames, masks: depths))
                frames = []
                depths = []
            }
            for i in 0..<activity.length {
                if let step = trip.sample(at: Double(i) / 60, on: panel) {
                    frames.append(step.frame)
                    depths.append(.route(step.depth))
                } else { flush(i) }
            }
            flush(activity.length)
            runs = paths
        } else if panel == .market {
            let turn = activity.action == .shortcut ? Self.shortTurn(route) : []
            var frames = [Delivery.Frame](), depths = [Depth]()
            for i in 0..<activity.length {
                let index = activity.drawing(at: activity.begin + i)
                let seconds = Double(index) / Double(route.fps)
                frames.append(i < turn.count ? turn[i] : route.frames[index])
                depths.append((route.bridge.enter..<route.bridge.leave).contains(seconds) ? .bridge : .street)
            }
            runs = [Run(first: 0, frames: frames, masks: depths)]
        } else { runs = [] }
    }

    func run(at tick: Int) -> Run? { runs.first { ($0.first..<$0.end).contains(tick) } }

    /// Reuse the smithy turn on the level pavement at the river. Walk a
    /// small arc to join the bakery path without climbing the bridge.
    private static func shortTurn(_ route: Delivery) -> [Delivery.Frame] {
        let donor = WalkSpan(.bakery, 697...817, .init(.market,720,812,150))
        let start = route.frames[1491], end = route.frames[3510]
        let steps = (0..<120).map { i -> RetargetedStep in
            let f = route.frames[697+i], t = CGFloat(i)/120
            let a = max(0, (t - 0.45)/0.55), u = a*a*(3-2*a)
            let x = start.x + (f.x-1282)*0.75 + (end.x-start.x+22.71)*u
            let y = start.y + (f.y-927)*0.75 + (end.y-start.y-4.365)*u
            return RetargetedStep(f, at: .init(.market,x,y,start.size+(end.size-start.size)*t), span: donor)
        }
        return RetargetedStep.planted(steps).map(\.frame)
    }
}
