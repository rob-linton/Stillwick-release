import AppKit
import AVFoundation

extension LivePlayback {
    /// Prepare a working day in a disposable town and run real players
    /// through a single construction settlement and a complete pause.
    static func testPlaces(_ views: [SkygardenView]) async throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let session = VillageSession.shared, streets = District(views.map(\.panel))
        let hour = NeighbourShift.duration, half = NeighbourShift.midpoint
        var sample = VillageState(seed: 71, streets: streets)
        sample.setPace(.generations)
        var receipts = [Receipt]()
        for _ in 0..<(24 * 60) {
            receipts += sample.advance(hour, streets: streets)
            guard sample.places.call?.action == .finish else { continue }
            if Set(sample.places.sites.map(\.street)) == Set(streets.visible) { break }
        }
        guard let job = sample.places.call, job.action == .finish,
              let panel = views.first(where: { $0.panel == job.street.panel }) else { throw Failure("No project") }
        receipts += sample.advance(half - 6 * VillageClock.rate, streets: streets)
        try VillageLedger(directory: root).commit(sample, events: receipts)
        defer {
            views.forEach { $0.stop() }
            session.runtime.close()
            try? FileManager.default.removeItem(at: root)
        }
        session.runtime.localInvitations = false
        try session.runtime.activate(support: root, channel: "Stillwick.Test." + UUID().uuidString,
                                     streets: streets) { _ in false }
        func layer(_ view: SkygardenView, _ name: String) -> CALayer? {
            view.layer?.sublayers?.first { $0.name == "Stillwick." + name }
        }
        func ready() -> Bool {
            views.allSatisfy {
                $0.video.isReadyForDisplay && $0.video.player?.isMuted == true && $0.video.player?.rate == 1 &&
                layer($0, "Places")?.isHidden == false &&
                layer($0, "Places")?.sublayers?.isEmpty == false
            }
        }
        print("Starting", job.kind, job.street, "at", sample.elapsed, LiveResources())
        views.forEach { $0.play(sound: false) }
        try await wait("Missing project or artisan", attempts: 240) {
            ready() && layer(panel, "Family.0")?.sublayers?.first?.animation(forKey: "contentsRect") != nil
        }
        let players = views.compactMap { $0.video.player as? AVQueuePlayer }
        try await traceRest(views, seconds: 8)
        guard session.runtime.state.places.sites[job.site].progress == 2 else { throw Failure("Early completion") }
        views.forEach { $0.play(sound: false) }
        try await wait("No finish on resume", attempts: 300) {
            ready() && session.runtime.state.elapsed > job.start + half + VillageClock.rate
        }
        session.settle(holding: views)
        let final = session.runtime.state
        sample.advance(final.elapsed - sample.elapsed, streets: streets)
        guard final == sample, final.valid, final.places.sites[job.site].built,
              final.bulletins.filter({ $0.tick == job.start + half && $0.kind == .place }).count == 1,
              players.count == views.count else { throw Failure("Project failed to settle once") }
        for (view, player) in zip(views, players) {
            view.stop()
            try stopped(view.video, player)
            guard layer(view, "Places") == nil && layer(view, "Glimmers") == nil else {
                throw Failure("Held onto landmark layers")
            }
        }
        session.runtime.close()
        guard try VillageLedger(directory: root).restore() == final else { throw Failure("Missing settlement") }
        print("Finished once at", final.elapsed, "released", players.count, "muted players", LiveResources())
    }
}
