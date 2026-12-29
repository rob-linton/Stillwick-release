import Foundation

/// One per presentation session, regardless of display count. Only the
/// app's owner supplies a writer. A projection can only sample the schedule.
struct VillageAgent {
    private(set) var state: VillageState
    private(set) var clock = VillageClock()
    private(set) var streets: District

    init(_ state: VillageState, streets: District) {
        self.state = state
        self.streets = streets
    }

    mutating func start(_ now: Double, streets: District) {
        if !streets.visible.isEmpty {
            state.redirect(streets)
            self.streets = streets
            clock.start(now)
        }
    }

    @discardableResult
    mutating func update(_ now: Double, pausing: Bool = false) -> [Receipt] {
        let ticks = pausing ? clock.pause(now) : clock.sample(now)
        return state.advance(ticks, streets: streets)
    }
}
