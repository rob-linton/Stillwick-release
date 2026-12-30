/// A reply is just an index into the owner's immutable options. During
/// projection the day and slot travel on the existing numbered confirmation.
/// No inference or additional clock runs in the system saver.
extension Invitation {
    var signal: Int? {
        guard valid, provider == TeaRanker.version, let slot = Self.guests.firstIndex(of: guest) else { return nil }
        return day * 10 + slot
    }
}
