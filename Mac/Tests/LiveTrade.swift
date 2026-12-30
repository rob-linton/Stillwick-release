import AppKit
import AVFoundation

extension LivePlayback {
    /// Interrupt the first flour delivery while it is in the merchant's
    /// hands. The real players and compositor stay attached for a minute.
    static func testTrade(_ views: [SkygardenView]) async throws {
        let session = VillageSession.shared
        let midpoint = NeighbourShift.midpoint
        guard let market = views.first(where: { $0.panel == .market }) else { throw Failure("Need the market") }
        func sack() -> CALayer? {
            let counter = market.layer?.sublayers?.first { $0.name == "Stillwick.Counter.oven" }
            guard let prop = counter?.sublayers?.last, prop.contents != nil, !prop.isHidden else { return nil }
            return prop
        }
        views.forEach { $0.play(sound: false) }
        try await wait("Missing flour delivery", attempts: 420) {
            sack()?.animation(forKey: "position") != nil
        }
        try await Task.sleep(for: .milliseconds(100))
        session.settle(holding: views)
        let paused = session.runtime.state
        guard (midpoint-30..<midpoint).contains(paused.elapsed), paused.neighbourhood.flour == 1,
              let pose = sack(), pose.animationKeys()?.isEmpty ?? true else {
            throw Failure("Pause missed the incoming parcel at tick \(paused.elapsed)")
        }
        let position = pose.position
        let queues = views.map { $0.video.player }
        try await measureRest(views, seconds: 60)
        guard sack()?.position == position, paused == session.runtime.state else { throw Failure("Trade advanced at rest") }
        views.forEach { $0.play(sound: false) }
        try await wait("Delivery failed to complete") {
            session.runtime.state.elapsed > midpoint + 60 && sack() == nil
        }
        let resumed = session.runtime.state
        var reference = paused
        reference.advance(resumed.elapsed - paused.elapsed, streets: District(views.map(\.panel)))
        guard resumed == reference, resumed.neighbourhood.flour == 3, resumed.neighbourhood.market.imports == 1,
              zip(views,queues).allSatisfy({ view, queue in
                  view.video.player === queue && queue?.rate == 1 && queue?.isMuted == true
              }) else { throw Failure("Duplicated transfer or replaced a paused movie") }
        print("One flour delivery, paused at", paused.elapsed, "resumed through", resumed.elapsed,
              "using the same", views.count, "queues")
    }
}
