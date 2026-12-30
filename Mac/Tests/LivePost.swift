import AppKit
import AVFoundation

extension LivePlayback {
    /// Start at the first cargo takeoff in a private village. The real clock
    /// and player queues handle the crossing and the delivery after resume.
    static func testPost(_ views: [SkygardenView]) async throws {
        let session = VillageSession.shared
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let streets = District(views.map(\.panel))
        let hour = NeighbourShift.duration, rate = VillageClock.rate
        var expected = VillageState(seed: 71, streets: streets)
        var events = [Receipt]()
        for _ in 0..<96 {
            events += expected.advance(hour, streets: streets)
            if expected.post.flight?.cargo == true { break }
        }
        guard let flight = expected.post.flight, flight.cargo, flight.start == expected.elapsed,
              Set(flight.route.map(\.panel)) == Set(views.map(\.panel)),
              let from = views.first(where: { $0.panel == flight.route.first?.panel }),
              let to = views.first(where: { $0.panel == flight.route.last?.panel })
        else { throw Failure("No complete cargo route across the test panels") }
        defer {
            views.forEach { $0.stop() }
            session.runtime.close()
            try? FileManager.default.removeItem(at: root)
        }
        try VillageLedger(directory: root).commit(expected, events: events)
        session.runtime.localInvitations = false
        try session.runtime.activate(support: root, channel: "Stillwick.Test." + UUID().uuidString,
                                     streets: streets) { _ in false }
        func stage(_ view: SkygardenView) -> CALayer? {
            view.layer?.sublayers?.first { $0.name == "Stillwick.AirMail" }
        }
        func keel(_ view: SkygardenView) -> CALayer? {
            stage(view)?.sublayers?.first?.sublayers?.first { $0.name == "Stillwick.PostKeel" }
        }
        func moving(_ view: SkygardenView) -> Bool {
            view.video.isReadyForDisplay && view.video.player?.isMuted == true && view.video.player?.rate == 1 &&
                stage(view)?.isHidden == false && keel(view)?.animation(forKey: "position") != nil
        }

        views.forEach { $0.play(sound: false) }
        try await wait("Missing cargo players or route", attempts: 240) { views.allSatisfy(moving) }
        let players = views.compactMap { $0.video.player as? AVQueuePlayer }
        let uptime = CACurrentMediaTime(), cpu = clock()
        try await wait("Missed the loading dock", attempts: 280) {
            session.runtime.state.elapsed >= flight.start + 9 * rate
        }
        guard let x = keel(from)?.presentation()?.position.x, players.count == views.count
        else { throw Failure("Missing ship at the loading dock") }
        try await wait("Ship never left the loading dock", attempts: 160) {
            guard let next = keel(from)?.presentation()?.position.x else { return false }
            return abs(next - x) > 24 && session.runtime.state.elapsed >= flight.start + 14 * rate
        }
        let load = Double(clock() - cpu) * 100 / Double(CLOCKS_PER_SEC) / (CACurrentMediaTime() - uptime)
        print("Parcel", flight.letter, flight.route, LiveResources(), "CPU % of one core", load)
        // Sleep past the original arrival. traceRest verifies every animation
        // key, both movie clocks and the shared deadline without polling.
        try await traceRest(views, seconds: 20)
        let paused = session.runtime.state
        expected.advance(paused.elapsed - expected.elapsed, streets: streets)
        guard expected == paused, paused.post.flight == flight,
              paused.post.letters.first(where: { $0.id == flight.letter })?.phase == .flying
        else { throw Failure("Held post changed before delivery") }
        for view in views {
            guard let layer = stage(view), let parent = layer.superlayer, let body = keel(view),
                  let path = PostalPath(flight, on: view.panel,
                      window: layer.convert(parent.bounds, from: parent).intersection(layer.bounds))
            else { throw Failure("Missing held flight") }
            let at = path.anchor(CGFloat(paused.elapsed - flight.start) / CGFloat(rate))
            guard hypot(body.position.x - at.x, body.position.y - at.y) < 1
            else { throw Failure("Held ship left its saved route on \(view.panel)") }
        }

        views.forEach { $0.play(sound: false) }
        try await wait("No arrival on the destination panel", attempts: 280) {
            guard let layer = stage(to), let parent = layer.superlayer,
                  let point = keel(to)?.presentation()?.position,
                  session.runtime.state.elapsed >= flight.start + 23 * rate else { return false }
            return views.allSatisfy(moving) && layer.convert(parent.bounds, from: parent).contains(point)
        }
        guard zip(views, players).allSatisfy({ $0.video.player === $1 }) else {
            throw Failure("A player was replaced during the flight")
        }
        try await wait("Missing cargo delivery", attempts: 190) {
            session.runtime.state.elapsed >= flight.start + hour
        }
        session.settle(holding: views)
        let final = session.runtime.state
        expected.advance(final.elapsed - expected.elapsed, streets: streets)
        views.forEach { $0.stop() }
        for (view, player) in zip(views, players) {
            try stopped(view.video, player)
            guard stage(view) == nil else { throw Failure("Retained flight layers after stop") }
        }
        session.runtime.close()
        let arrivals = final.post.log.filter { $0.letter == flight.letter && $0.step == .delivered }
        guard expected == final, final.valid, arrivals.count == 1, arrivals.first?.street == flight.route.last,
              try VillageLedger(directory: root).restore() == final else { throw Failure("Delivery failed to persist once") }
        print("Paused at", paused.elapsed, "delivered once at", final.elapsed, "released", players.count,
              "muted queues", LiveResources())
    }
}
