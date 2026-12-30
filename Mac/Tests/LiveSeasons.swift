import AppKit
import AVFoundation

extension LivePlayback {
    /// Reach an actual midnight in a temporary register. Hold the same
    /// players across a seasonal boundary while each street changes paint.
    static func testSeasons(_ views: [SkygardenView]) async throws {
        let session = VillageSession.shared
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let streets = District(views.map(\.panel))
        var initial = VillageState(seed: 1, streets: streets)
        initial.setPace(.generations)
        var records = [Receipt]()
        for _ in 0..<480 {
            var next = initial
            let events = next.advance(NeighbourShift.duration, streets: streets)
            if next.season == .winter { break }
            records += events
            initial = next
        }
        guard initial.season == .autumn, initial.date.hour == 23 else { throw Failure("No winter crossing") }
        records += initial.advance(NeighbourShift.duration - 360, streets: streets)
        try VillageLedger(directory: root).commit(initial, events: records)
        defer {
            views.forEach { $0.stop() }
            session.runtime.close()
            try? FileManager.default.removeItem(at: root)
        }
        try session.runtime.activate(support: root, channel: "Stillwick.Test." + UUID().uuidString,
                                     streets: streets) { _ in false }
        func layer(_ view: SkygardenView, _ name: String) -> CALayer? {
            view.layer?.sublayers?.first { $0.name == "Stillwick." + name }
        }
        func positions(_ count: Int) throws -> [CGPoint] {
            try views.map { view in
                guard let air = layer(view, "Breeze")?.sublayers, air.count == count,
                      let point = air[count/2].presentation()?.position,
                      air.allSatisfy({ $0.animation(forKey: "position") != nil }),
                      view.video.player?.isMuted == true, view.video.player?.rate == 1,
                      layer(view, "Season")?.contents != nil else { throw Failure("Missing motion or unexpected audio") }
                return point
            }
        }
        views.forEach { $0.play(sound: false) }
        try await wait("Autumn street not ready") {
            views.allSatisfy { layer($0, "Breeze")?.sublayers?.count == 18 && $0.video.isReadyForDisplay }
        }
        let players = views.map { $0.video.player! }
        let before = try positions(18)
        try await Task.sleep(for: .milliseconds(350))
        let after = try positions(18)
        guard zip(before, after).allSatisfy({ $0 != $1 }) else { throw Failure("Leaves did not fall") }
        try await wait("Winter streets not ready", attempts: 220) {
            session.runtime.state.season == .winter &&
                views.allSatisfy { layer($0, "Breeze")?.sublayers?.count == 54 }
        }
        try await Task.sleep(for: .milliseconds(150))
        let snow = try positions(54)
        try await Task.sleep(for: .milliseconds(450))
        let later = try positions(54)
        guard zip(snow, later).allSatisfy({ $0.y > $1.y }),
              zip(views, players).allSatisfy({ $0.video.player === $1 }),
              session.runtime.state.neighbourhood.bookings.isEmpty else { throw Failure("Incorrect winter handover") }
        print("Leaves to snowfall on", views.count, "streets, same players and quiet appointments", LiveResources())
        try await traceRest(views, seconds: 5)
        views.forEach { $0.play(sound: false) }
        try await wait("Held snow did not resume", attempts: 160) {
            views.allSatisfy { layer($0, "Breeze")?.sublayers?.first?.animation(forKey: "position") != nil }
        }
        print("Snow stopped during the transition and resumed from the held date")
    }
}
