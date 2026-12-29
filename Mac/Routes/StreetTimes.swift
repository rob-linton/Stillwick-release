import Foundation

enum StreetTimes {
    static func smith(to panel: StreetPanel) -> TimeInterval {
        panel == .market ? 0 : 21
    }

    static func duration(to panel: StreetPanel) -> TimeInterval {
        switch panel {
        case .east: return 26
        case .west: return 38
        case .market: return 0
        }
    }
}
