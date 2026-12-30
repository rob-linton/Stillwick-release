/// Seasonal changes to hourly calls. The market still checks availability,
/// reserves the goods, and honours shop closures and family appointments.
extension VillageSeason {
    /// Autumn's second picking is a separate afternoon shift.
    func yield(at hour: Int) -> Int {
        switch self {
        case .spring: return 1
        case .summer: return 2
        case .autumn: return hour == 15 ? 1 : 2
        case .winter: return 0
        }
    }

    var reorderAt: Int {
        switch self {
        case .spring, .summer: return 3
        case .autumn: return 1
        case .winter: return 5
        }
    }

    /// After supper, the baker checks for a remembered lesson. In winter a
    /// recent pupil can still get help after a day without flour or a lesson.
    /// Memory dates count witnessed market days even in Generations.
    func offersBread(on day: Int, known: [Recollection], draw: inout VillageRandom) -> Bool {
        guard !known.contains(where: { $0.kind == .gave && day - $0.day < 2 }) else { return false }
        let lastLesson = known.contains {
            $0.kind == .taught && $0.other == .child && (0...(self == .winter ? 3 : 0)).contains(day - $0.day)
        }
        return lastLesson && (self == .winter || Person.baker.character.generosity > draw.choose(12))
    }
}
