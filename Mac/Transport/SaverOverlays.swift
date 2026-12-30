/// Sent with the immutable presentation. These preferences live outside
/// the village ledger and never influence playback permission or sound.
struct SaverOverlays: Codable, Equatable, Sendable {
    var welcome = true
    var journal = true
    var meter = true
    var everyDisplay = true

    func onStreet(first: Bool) -> Self {
        let visible = first || everyDisplay
        return Self(welcome: welcome && first, journal: journal && visible,
                    meter: meter && visible, everyDisplay: everyDisplay)
    }
}
