/// Begin a fresh delivery only while there is time to return before nightfall.
/// The village day begins at 06:00. The interval at home belongs to the new
/// round, keeping its receipt origin fixed across a save, redirect or restart.
enum WorkshopHours {
    private static let hour = NeighbourShift.duration
    private static let day = 24 * hour

    static func atHome(from tick: Int, season: VillageSeason) -> Int? {
        let last: Int
        switch season {
        case .winter: last = 15
        case .summer: last = 17
        case .spring, .autumn: last = 16
        }
        let sinceOpening = tick % day
        return sinceOpening >= (last - 6) * hour ? day - sinceOpening : nil
    }

    static func valid(_ wait: Int?, from start: Int) -> Bool {
        guard let wait else { return true } // Includes in-flight Stage 08 errands.
        return wait > 0 && wait <= 15 * hour && (start + wait).isMultiple(of: day)
    }
}
