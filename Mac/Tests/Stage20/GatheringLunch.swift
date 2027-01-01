import AppKit

/// Exercise the two day-one offers that put the loaf, the library
/// inspection and the delivery wagon on the same stretch of paving.
@MainActor enum GatheringLunch {
    static func review(bundle: Bundle, out: URL) async throws {
        for (panel, recipient) in [(StreetPanel.market, Neighbour.fruit), (.west, .post)] {
            let streets = District([panel])
            var state = VillageState(seed: 71, streets: streets)
            state.advance(9_900, streets: streets)
            let plan = HelpRequest(state)!.plan
            let label = plan.options.firstIndex { $0.recipient == recipient }!
            state.record(plan.choice(at: label)!)
            state.advance(NeighbourShift.duration, streets: streets)

            let scene = state.familyScene.first!
            precondition(scene.panel == panel && scene.gathering?.kind == .library)
            precondition(state.elapsed == scene.start + NeighbourShift.midpoint)
            let bookings = NeighbourPlan(state).bookings
            let occupied = Set(bookings.map(\.site))
            let pair = bookings.filter { $0.person == .baker || $0.person == recipient }
            let site: NeighbourSite = panel == .market ? .fruitCart : .postOffice
            precondition(pair.count == 2 && pair.allSatisfy { $0.site == site })
            GatheringChecks.geometry(scene, day: state.lineage.day, occupied: occupied, lunch: pair.map(\.target))

            let march = FamilyMarch(scene, day: state.lineage.day, avoiding: occupied)
            let c = march.lane.counter
            let run = state.neighbourhood.cartRun!
            let road = CartRoad(run, district: streets, panel: panel)!
            // The engine extends 128 units left of its pivot in CartInk.
            let planEdge = c.x + GatheringPlan.width / 2 * c.height / 200
            precondition(planEdge < road.stop.x - 128 * road.stop.height / 200)
            try await ReviewClip.draw(state, streets: streets, name: recipient.rawValue, panel: panel,
                                      stop: c, center: c.x + (panel == .market ? 82 : 160),
                                      count: 1, bundle: bundle, directory: out)
        }
    }
}
