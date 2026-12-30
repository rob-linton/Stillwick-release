import Foundation

extension HelpTests {
    /// Exercise both choices over a full watched year. The projection
    /// receives only the decision codes. Check the full village at every
    /// transition, including the watcher's return on the following day.
    static func calendar() throws {
        var lunches = 0, invitations = 0, restored = 0, meals = 0, missed = 0
        for seed in 1...12 {
            var owner = VillageState(seed: UInt64(seed), streets: streets)
            if seed > 4 { owner.setPace(.generations) }
            var projection = owner
            func advance(_ ticks: Int) {
                let events = owner.advance(ticks, streets: streets)
                let shown = projection.advance(ticks, streets: streets)
                precondition(owner.valid && owner == projection && events == shown)
            }
            for day in 1...360 {
                advance((day-1)*24*hour + 5*hour + half - owner.elapsed)
                precondition(owner.date.hour == 11 && owner.date.minute == 30)
                if let request = HelpRequest(owner), let index = rank(request.plan) {
                    let offer = request.plan.choice(at: index)!
                    var screen = living(projection)
                    screen.project(offer.signal!)
                    projection = screen.state
                    owner.record(offer)
                    lunches += 1
                }
                advance(half)
                advance(half)
                advance(6*hour)
                precondition(owner.date.hour == 18 && owner.date.minute == 30)
                if let request = TeaRequest(owner), let guest = TeaWorker.rank(request.options) {
                    let visit = TeaWorker.rank(request.visits.map(\.input))
                    let invitation = request.invitation(label: guest, visit: visit)!
                    var screen = living(projection)
                    screen.project(invitation.signal!)
                    projection = screen.state
                    owner.record(invitation)
                    invitations += 1
                }
                advance(2*hour)
                if day.isMultiple(of: 16) {
                    let data = try JSONEncoder().encode(owner)
                    owner = try JSONDecoder().decode(VillageState.self, from: data)
                    precondition(owner == projection)
                    restored += 1
                }
            }
            meals += owner.neighbourhood.market.homes.meals
            missed += owner.neighbourhood.market.homes.missed
        }
        precondition(lunches > 0 && invitations > 0 && restored == 264 && meals == 43_200 && missed == 0)
        print("4320 days, \(lunches) lunches, \(invitations) invitations, \(restored) restores and \(meals) meals matched")
    }
}
