import CoreGraphics

/// The animation follows the same booked call on either side of settlement.
/// No new simulation state, catch roll or clock is needed on the presenter.
enum FishingTrip {
    case soundings, landing

    static func reserve(in state: VillageState, streets: [StreetPanel]) -> NeighbourPlan.Booking? {
        let neighbourhood = state.neighbourhood
        guard let shift = state.shift(.fisher), shift.task == .work,
              let order = neighbourhood.bookings.first(where: { $0.call.traveller == .fisher }) else { return nil }
        let trip: FishingTrip
        switch order.call {
        case .cast: trip = .landing
        case .work(.fisher) where neighbourhood.market.tackle > 0: trip = .soundings
        default: return nil
        }
        // When both wings are open he changes banks after lunch. Keep the
        // main river within reach even when neither wing is on display.
        let banks: [NeighbourSite] = state.date.hour < 12 ? [.fishing, .quay, .bank] : [.quay, .fishing, .bank]
        guard let bank = banks.first(where: { streets.contains($0.lane.panel) }) else { return nil }
        return .init(person: .fisher, shift: shift, site: bank, fishing: trip)
    }

    // Lifting the rod takes a fraction of a second. Give the fish a
    // moment to swing clear of the water before the angler folds his rod.
    static func haulPhase(_ offset: Int) -> CGFloat {
        switch offset {
        case ..<40: return CGFloat(offset) * 24 / CGFloat(VillageClock.rate)
        case ..<140: return 16 + CGFloat(offset-40) * 19 / 100
        default: return min(47, 35 + CGFloat(offset-140) * 24 / CGFloat(VillageClock.rate))
        }
    }

    static let haulLength = 173
    static let strike = 15    // first visible fish at the market's half hour
    static let castLength = 2 * VillageClock.rate

    func cue(_ booking: NeighbourPlan.Booking, strides: Int, at tick: Int) -> NeighbourCue {
        let start = booking.shift.start
        let upstream = booking.site.lane.approach < 0
        let walk = min(552, strides * 54 + 14)
        let turn = 30
        let cast = start + walk + (upstream ? turn : 0)
        let haul = start + NeighbourShift.midpoint - Self.strike
        let stow = haul + Self.haulLength
        let home = stow + (upstream ? 0 : turn)
        func part(_ from: Int, _ to: Int, _ clip: String, _ back: Bool = false) -> NeighbourCue {
            NeighbourCue(booking: booking, start: from, end: to, clip: clip, reversed: back, strides: strides)
        }
        if tick < start + walk { return part(start, start+walk, "walk") }
        if tick < cast { return part(start+walk, cast, "turn") }
        if tick < cast + Self.castLength { return part(cast, cast + Self.castLength, "cast", upstream) }
        if tick < haul { return part(cast + Self.castLength, haul, "watch", upstream) }
        if tick < stow { return part(haul, stow, "haul", upstream) }
        if tick < home { return part(stow, home, "turn") }
        if tick < home + walk { return part(home, home+walk, "walk", true) }
        return part(home+walk, booking.shift.end, "outside")
    }
}
