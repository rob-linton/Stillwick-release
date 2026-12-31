/// Sent with the immutable presentation. These preferences live outside
/// the village ledger and never influence playback permission or sound.
struct SaverOverlays: Codable, Equatable, Sendable {
    var welcome = true
    var journal = true
    var meter = true
    var everyDisplay = false
    var meterEveryDisplay = false

    func onStreet(first: Bool) -> Self {
        let visible = first || everyDisplay
        return Self(welcome: welcome && first, journal: journal && visible,
                    meter: meter && (first || meterEveryDisplay),
                    everyDisplay: everyDisplay, meterEveryDisplay: meterEveryDisplay)
    }
}
