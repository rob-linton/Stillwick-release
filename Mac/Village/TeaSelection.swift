/// One owner confirmation carries both labels. The original day and tea
/// slot remain in the lower range. Zero in the upper range means rules.
extension Invitation {
    private static let stride = 250_000_000

    var signal: Int? {
        guard valid, provider == TeaRanker.version, let slot = Self.guests.firstIndex(of: guest) else { return nil }
        return day * 10 + slot + ((visitSlot ?? -1) + 1) * Self.stride
    }

    static func read(_ value: Int) -> (day: Int, guest: Int, visit: Int?)? {
        let visit = value / stride, day = (value % stride) / 10, slot = value % 10
        guard (0...5).contains(visit), (1...24_000_000).contains(day), guests.indices.contains(slot) else { return nil }
        return (day, slot, visit == 0 ? nil : visit-1)
    }
}
