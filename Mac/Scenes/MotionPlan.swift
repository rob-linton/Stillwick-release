import Foundation

/// The apron, steps, head and hair travel together. Only outings can have
/// more than one visible interval per action. Derive those from the route.
struct MotionPlan {
    private struct Visit {
        let key: MotionKey
        let end: Int
    }
    private var crossings = [Activity: [Visit]]()

    init(route: Delivery) {
        for (action, wing) in [(Activity.east, StreetPanel.east), (.west, .west)] {
            let trip = StreetJourney(to: wing, route: route)
            let count = Int(StreetTimes.duration(to: wing) * Double(VillageClock.rate))
            let span = ActivitySpan(action: action, begin: 0, length: count, source: 0..<count)
            var visits = [Visit]()
            for panel in [StreetPanel.market, wing] {
                let path = WalkingPath(activity: span, panel: panel, route: route, trip: trip)
                for run in path.runs {
                    let key = MotionKey(action: action, panel: panel, first: run.first)
                    visits.append(Visit(key: key, end: run.end))
                }
            }
            crossings[action] = visits.sorted { $0.key.first < $1.key.first }
        }
    }

    /// Called from the existing presentation alarm, at most a second apart.
    /// The next round always begins with the delivery, regardless of job.
    func required(_ state: VillageState, visible: Set<StreetPanel>) -> [MotionKey] {
        let plan = state.schedule
        let limit = state.phase + 2 * VillageClock.rate
        var result = [MotionKey]()
        for span in plan.spans where span.end > state.phase && span.begin <= limit {
            if let visits = crossings[span.action] {
                for visit in visits where visible.contains(visit.key.panel)
                    && span.begin + visit.end > state.phase && span.begin + visit.key.first <= limit {
                    result.append(visit.key)
                }
            } else if visible.contains(.market) {
                result.append(MotionKey(action: span.action, panel: .market, first: 0))
            }
        }
        if limit >= plan.end && visible.contains(.market) {
            result.append(MotionKey(action: .deliver, panel: .market, first: 0))
        }
        return result
    }
}
