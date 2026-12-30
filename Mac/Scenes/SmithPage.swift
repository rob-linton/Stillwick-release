import Foundation

/// Reuse one page across repeated hammer strokes and glances. The travelling
/// page contains a complete out-and-back walk, including both turns.
enum SmithPage: String, GesturePage {
    case forge, exchange, doorway, visit

    var clips: [String] {
        switch self {
        case .forge: return ["rest", "work", "watch"]
        case .exchange: return ["greet", "rest", "receive"]
        case .doorway: return ["depart", "vacant", "arrive"]
        case .visit: return ["stand", "walk", "turn"]
        }
    }

    static func market(_ work: Gesture, schedule: Schedule) -> Self {
        switch work.clip {
        case "greet", "receive": return .exchange
        case "rest" where work.start == schedule.offer: return .exchange
        case "depart", "vacant", "arrive": return .doorway
        default: return .forge
        }
    }

    /// Use the same gesture boundaries as presentation. The private copy
    /// only looks ahead, never publishing events, time or new bookings.
    static func required(_ state: VillageState, visible: Set<StreetPanel>) -> [Self] {
        guard !visible.isEmpty else { return [] }
        var cursor = state, result = [Self]()
        let end = state.elapsed + VillageClock.rate * 2
        let district = District(Array(visible))
        while cursor.elapsed <= end {
            let plan = cursor.schedule, work = Workshop.action(cursor)
            if visible.contains(.market), cursor.phase >= (cursor.job.overnight ?? 0) {
                let page = market(work, schedule: plan)
                if !result.contains(page) { result.append(page) }
            }
            if plan.smithAway.contains(cursor.phase), visible.contains(cursor.job.smith.panel),
               !result.contains(.visit) { result.append(.visit) }
            let delta = work.end - cursor.phase
            guard delta > 0, cursor.elapsed + delta <= end else { break }
            cursor.advance(delta, streets: district)
        }
        return result
    }
}
