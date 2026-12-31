/// A task describes what the shared worker is doing, independently of
/// its allocations, token rate and the separate Metal timing dial.
extension CognitionTask {
    var displayName: String {
        switch self {
        case .resident: return "Resident reasoning"
        case .community: return "Community deliberation"
        case .forecast: return "Policy forecast"
        case .evaluation: return "Outcome evaluation"
        case .memory: return "Memory consolidation"
        }
    }
}
