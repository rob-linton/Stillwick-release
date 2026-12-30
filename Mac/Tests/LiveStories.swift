import AppKit
import AVFoundation

extension LivePlayback {
    /// Interrupt a real gift at the approach. Both players rejoin the
    /// original meeting and a reopened ledger must contain one transfer.
    static func testStories(_ views: [SkygardenView]) async throws {
        let session = VillageSession.shared
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let streets = District(views.map(\.panel))
        let hour = NeighbourShift.duration
        var expected = VillageState(seed: 71, streets: streets)
        let events = expected.advance(9 * hour + 465, streets: streets)
        guard let event = expected.stories.current, event.kind == .share,
              let street = views.first(where: { $0.panel == event.street.panel })
        else { throw Failure("Missing first spare portion") }
        try VillageLedger(directory: root).commit(expected, events: events)
        defer {
            views.forEach { $0.stop() }
            session.runtime.close()
            try? FileManager.default.removeItem(at: root)
        }
        session.runtime.localInvitations = false
        try session.runtime.activate(support: root, channel: "Stillwick.Test." + UUID().uuidString,
                                     streets: streets) { _ in false }
        func carrier() -> CALayer? {
            street.layer?.sublayers?.first { layer in
                layer.sublayers?.contains(where: { $0.name == "Stillwick.Parcel" && $0.contents != nil }) == true
            }
        }
        views.forEach { $0.play(sound: false) }
        try await wait("Missing first carrier", attempts: 170) {
            carrier()?.name == "Stillwick.Family.0" &&
                views.allSatisfy { $0.video.isReadyForDisplay && $0.video.player?.isMuted == true }
        }
        let players = views.map { $0.video.player }
        let start = CACurrentMediaTime(), cpu = clock()
        let initial = carrier()?.sublayers?.first?.presentation()?.contentsRect
        try await wait("Both hands must reach the meeting") {
            session.runtime.state.elapsed > event.tick - 180 &&
                carrier()?.sublayers?.first?.presentation()?.contentsRect != initial
        }
        let load = 100 * Double(clock() - cpu) / Double(CLOCKS_PER_SEC) / (CACurrentMediaTime() - start)
        print("Offer", event.cast, event.street, LiveResources(), "CPU % of one core", load)
        // Remain paused across two whole street hours, including the point
        // where both the visit and its ledger entry would have completed.
        try await traceRest(views, seconds: 64)
        let paused = session.runtime.state
        expected.advance(paused.elapsed-expected.elapsed, streets: streets)
        guard paused == expected, paused.elapsed < event.tick, carrier()?.name == "Stillwick.Family.0"
        else { throw Failure("The portion moved before the handover") }
        views.forEach { $0.play(sound: false) }
        try await wait("The guest did not take the parcel", attempts: 180) {
            session.runtime.state.elapsed >= event.tick + 60 && carrier()?.name == "Stillwick.Family.1"
        }
        guard zip(views, players).allSatisfy({ $0.video.player === $1 && $1?.rate == 1 && $1?.isMuted == true })
        else { throw Failure("Player replaced or audible") }
        session.settle(holding: views)
        let final = session.runtime.state
        expected.advance(final.elapsed-expected.elapsed, streets: streets)
        session.runtime.close()
        guard expected == final, final.valid, final.stories.history.last == event,
              try VillageLedger(directory: root).restore() == final else { throw Failure("Gift did not survive") }
        print("Gift paused at", paused.elapsed, "resumed through", final.elapsed, "once on", views.count, "players")
    }
}
