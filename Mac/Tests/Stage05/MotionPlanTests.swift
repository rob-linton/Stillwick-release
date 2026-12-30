import Foundation

enum MotionPlanTests {
    /// Independently collect visible intervals from the scheduled walk,
    /// including gaps inside buildings and the first action of the next lap.
    static func check(_ images: CastArt) {
        let plan = MotionPlan(route: images.art.route)
        let all = StreetPanel.allCases
        let views: [Set<StreetPanel>] = (0..<(1 << all.count)).map { mask in
            Set(all.indices.filter { mask & (1 << $0) != 0 }.map { all[$0] })
        }
        var count = 0
        for wing in [District(), .east, .west] {
            var state = VillageState(seed: 557, streets: wing)
            for _ in 0..<2 {
                let schedule = state.schedule
                var intervals = [(Range<Int>, MotionKey)]()
                for span in schedule.spans {
                    for panel in all {
                        let path = WalkingPath(activity: span, panel: panel, route: images.art.route,
                                               trip: images.journey(for: span.action))
                        for run in path.runs {
                            let range = (span.begin + run.first)..<(span.begin + run.end)
                            intervals.append((range, MotionKey(action: span.action, panel: panel, first: run.first)))
                        }
                    }
                }
                let horizon = 2 * VillageClock.rate
                intervals.append((schedule.end..<(schedule.end + horizon),
                                  MotionKey(action: .deliver, panel: .market, first: 0)))
                intervals.sort { $0.0.lowerBound < $1.0.lowerBound }
                var checks = Set<Int>()
                for (range, _) in intervals {
                    for pivot in [range.lowerBound, range.upperBound, range.lowerBound - horizon] {
                        checks.formUnion((pivot-1)...(pivot+1))
                    }
                }
                for t in checks.sorted() where (0..<schedule.end).contains(t) {
                    state.advance(t - state.phase, streets: wing)
                    for visible in views {
                        let window = t..<(t + horizon + 1)
                        let expected = intervals.compactMap { range, key in
                            range.overlaps(window) && visible.contains(key.panel) ? key : nil
                        }
                        precondition(plan.required(state, visible: visible) == expected)
                        count += 1
                    }
                }
                state.advance(schedule.end - state.phase, streets: wing)
            }
        }
        print("Checked", count, "movement selections, including hidden, reversed and three-panel visits")
    }
}
