import AppKit
import AVFoundation

extension LivePlayback {
    /// Freeze a work page before the harvest goes into stock. Resume
    /// through settlement and the swap back to separate furniture.
    static func testWork(_ views: [SkygardenView]) async throws {
        let session = VillageSession.shared
        let half = NeighbourShift.midpoint
        func layer(_ name: String) -> CALayer? {
            for view in views {
                if let stage = view.layer?.sublayers?.first(where: { $0.name == name && !$0.isHidden }) {
                    return stage.sublayers?.first
                }
            }
            return nil
        }
        let worker = "Stillwick.Neighbour.fruit", tree = "Stillwick.Station.fruit"
        views.forEach { $0.play(sound: false) }
        try await wait("Harvest did not start", attempts: 450) {
            session.runtime.state.elapsed >= half-120 && layer(worker)?.animation(forKey: "contentsRect") != nil
                && layer(tree) == nil
        }
        session.settle(holding: views)
        let paused = session.runtime.state
        let queues = views.map { $0.video.player }
        guard (half-180..<half).contains(paused.elapsed), let drawing = layer(worker)?.contents,
              layer(tree) == nil else { throw Failure("Expected one resting harvest pose at \(paused.elapsed)") }
        let image = drawing as! CGImage
        guard image.width == 264, image.height == 324 else { throw Failure("Work page retained") }
        try await measureRest(views, seconds: 8)
        guard let held = layer(worker)?.contents, held as AnyObject === image else {
            throw Failure("Paused harvest drawing changed")
        }
        views.forEach { $0.play(sound: false) }
        try await wait("Harvest did not resume") {
            session.runtime.playing && layer(worker)?.animation(forKey: "contentsRect") != nil && layer(tree) == nil
        }
        try await wait("Missing planter after harvest", attempts: 180) {
            session.runtime.state.elapsed >= half+180 && layer(tree)?.contents != nil
        }
        let resumed = session.runtime.state
        var expected = paused
        expected.advance(resumed.elapsed - paused.elapsed, streets: District(views.map(\.panel)))
        guard resumed == expected, resumed.neighbourhood.fruit == paused.neighbourhood.fruit + 1,
              zip(views,queues).allSatisfy({ view, queue in
                  view.video.player === queue && queue?.rate == 1 && queue?.isMuted == true
              }) else { throw Failure("Unexpected harvest stock or movie queue") }
        print("Harvest held at", paused.elapsed, "resumed to", resumed.elapsed,
              "fruit", paused.neighbourhood.fruit, "to", resumed.neighbourhood.fruit, "same queues")
    }
}
