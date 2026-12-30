/// The clock advances in watched hours. The season follows the saved family
/// date, including extra days in Generations for lessons and ceremonies.
enum VillageSeason: String, Codable, CaseIterable, Sendable {
    case spring, summer, autumn, winter

    init(day: Int) {
        self = Self.allCases[(max(0, day) / 90) % Self.allCases.count]
    }

    /// Village minutes since midnight. Both light and sound follow dusk.
    var sunset: Int {
        switch self {
        case .spring: return 1130
        case .summer: return 1190
        case .autumn: return 1090
        case .winter: return 1030
        }
    }

    var title: String {
        switch self {
        case .spring: return "Spring"
        case .summer: return "Summer"
        case .autumn: return "Autumn"
        case .winter: return "Winter"
        }
    }
}

extension VillageState {
    var season: VillageSeason { VillageSeason(day: lineage.day) }
}
